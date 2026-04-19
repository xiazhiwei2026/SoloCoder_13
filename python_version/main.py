# 医学3D影像查看器 (Python版本)
# 支持 .nii 和 .nii.gz 格式
# 功能：3D体渲染、鼠标交互、视角还原

import sys
import os

from PyQt6.QtWidgets import (
    QApplication, QMainWindow, QWidget, QVBoxLayout, 
    QHBoxLayout, QPushButton, QFileDialog, QMessageBox,
    QStatusBar, QMenuBar, QMenu
)
from PyQt6.QtCore import Qt

import vtk
from vtk.qt.QVTKRenderWindowInteractor import QVTKRenderWindowInteractor


class MedicalImageViewer(QMainWindow):
    def __init__(self):
        super().__init__()
        
        self.initial_camera = None
        self.current_file_path = None
        self.volume = None
        self.renderer = None
        
        self.setup_ui()
        self.setup_vtk()
        
    def setup_ui(self):
        self.setWindowTitle("医学3D影像查看器")
        self.resize(1200, 800)
        
        central_widget = QWidget()
        self.setCentralWidget(central_widget)
        
        main_layout = QVBoxLayout(central_widget)
        
        button_layout = QHBoxLayout()
        
        self.open_button = QPushButton("打开文件")
        self.open_button.setMinimumSize(100, 35)
        self.open_button.clicked.connect(self.open_file)
        
        self.reset_button = QPushButton("还原")
        self.reset_button.setMinimumSize(100, 35)
        self.reset_button.clicked.connect(self.reset_view)
        
        button_layout.addWidget(self.open_button)
        button_layout.addWidget(self.reset_button)
        button_layout.addStretch()
        
        main_layout.addLayout(button_layout)
        
        self.vtk_widget = QVTKRenderWindowInteractor(central_widget)
        main_layout.addWidget(self.vtk_widget)
        
        self.statusBar = QStatusBar()
        self.setStatusBar(self.statusBar)
        self.statusBar.showMessage("就绪 - 请打开一个NIfTI文件 (.nii.gz)")
        
        self.setup_menu()
        
    def setup_menu(self):
        menubar = self.menuBar()
        
        file_menu = menubar.addMenu("文件")
        
        open_action = file_menu.addAction("打开")
        open_action.triggered.connect(self.open_file)
        
        file_menu.addSeparator()
        
        exit_action = file_menu.addAction("退出")
        exit_action.triggered.connect(self.close)
        
    def setup_vtk(self):
        self.render_window = self.vtk_widget.GetRenderWindow()
        
        self.renderer = vtk.vtkRenderer()
        self.renderer.SetBackground(0.1, 0.2, 0.3)
        self.render_window.AddRenderer(self.renderer)
        
        self.interactor = self.vtk_widget
        self.interactor_style = vtk.vtkInteractorStyleTrackballCamera()
        self.interactor.SetInteractorStyle(self.interactor_style)
        
        axes_actor = vtk.vtkAxesActor()
        
        self.orientation_widget = vtk.vtkOrientationMarkerWidget()
        self.orientation_widget.SetOutlineColor(0.93, 0.57, 0.13)
        self.orientation_widget.SetOrientationMarker(axes_actor)
        self.orientation_widget.SetInteractor(self.interactor)
        self.orientation_widget.SetViewport(0.0, 0.0, 0.2, 0.2)
        self.orientation_widget.SetEnabled(1)
        self.orientation_widget.InteractiveOn()
        
        self.render_window.Render()
        
    def open_file(self):
        file_path, _ = QFileDialog.getOpenFileName(
            self,
            "选择NIfTI文件",
            "",
            "NIfTI文件 (*.nii *.nii.gz);;所有文件 (*.*)"
        )
        
        if not file_path:
            return
            
        self.load_nifti_file(file_path)
        
    def load_nifti_file(self, file_path):
        try:
            self.statusBar.showMessage("正在加载文件...")
            
            reader = vtk.vtkNIFTIImageReader()
            reader.SetFileName(file_path)
            reader.Update()
            
            image_data = reader.GetOutput()
            
            if not image_data:
                QMessageBox.critical(self, "错误", "无法读取图像数据")
                self.statusBar.showMessage("错误：无法读取图像数据")
                return
                
            dimensions = image_data.GetDimensions()
            spacing = image_data.GetSpacing()
            origin = image_data.GetOrigin()
            
            info = f"图像尺寸: {dimensions[0]} x {dimensions[1]} x {dimensions[2]}, 体素大小: {spacing[0]:.2f} x {spacing[1]:.2f} x {spacing[2]:.2f}"
            self.statusBar.showMessage(info)
            
            self.current_file_path = file_path
            
            self.setup_volume_rendering(image_data)
            
        except Exception as e:
            QMessageBox.critical(self, "错误", f"加载文件时出错: {str(e)}")
            self.statusBar.showMessage("错误：加载文件失败")
            
    def setup_volume_rendering(self, image_data):
        scalar_range = image_data.GetScalarRange()
        min_value = scalar_range[0]
        max_value = scalar_range[1]
        
        color_transfer = vtk.vtkColorTransferFunction()
        color_transfer.AddRGBPoint(min_value, 0.0, 0.0, 0.0)
        color_transfer.AddRGBPoint(min_value + (max_value - min_value) * 0.25, 0.3, 0.2, 0.1)
        color_transfer.AddRGBPoint(min_value + (max_value - min_value) * 0.5, 0.6, 0.4, 0.2)
        color_transfer.AddRGBPoint(min_value + (max_value - min_value) * 0.75, 0.8, 0.6, 0.4)
        color_transfer.AddRGBPoint(max_value, 1.0, 1.0, 1.0)
        
        opacity_transfer = vtk.vtkPiecewiseFunction()
        opacity_transfer.AddPoint(min_value, 0.0)
        opacity_transfer.AddPoint(min_value + (max_value - min_value) * 0.3, 0.0)
        opacity_transfer.AddPoint(min_value + (max_value - min_value) * 0.5, 0.1)
        opacity_transfer.AddPoint(min_value + (max_value - min_value) * 0.7, 0.3)
        opacity_transfer.AddPoint(max_value, 0.8)
        
        gradient_opacity = vtk.vtkPiecewiseFunction()
        gradient_opacity.AddPoint(0.0, 0.0)
        gradient_opacity.AddPoint(90.0, 0.5)
        gradient_opacity.AddPoint(100.0, 1.0)
        
        volume_property = vtk.vtkVolumeProperty()
        volume_property.SetColor(color_transfer)
        volume_property.SetScalarOpacity(opacity_transfer)
        volume_property.SetGradientOpacity(gradient_opacity)
        volume_property.ShadeOn()
        volume_property.SetInterpolationTypeToLinear()
        volume_property.SetAmbient(0.4)
        volume_property.SetDiffuse(0.6)
        volume_property.SetSpecular(0.2)
        
        volume_mapper = vtk.vtkGPUVolumeRayCastMapper()
        volume_mapper.SetInputData(image_data)
        volume_mapper.SetSampleDistance(1.0)
        volume_mapper.AutoAdjustSampleDistancesOn()
        
        if self.volume:
            self.renderer.RemoveVolume(self.volume)
            
        self.volume = vtk.vtkVolume()
        self.volume.SetMapper(volume_mapper)
        self.volume.SetProperty(volume_property)
        
        self.renderer.AddVolume(self.volume)
        self.renderer.ResetCamera()
        
        self.save_initial_camera()
        
        self.render_window.Render()
        
    def save_initial_camera(self):
        camera = self.renderer.GetActiveCamera()
        
        self.initial_camera = {
            'position': camera.GetPosition(),
            'focal_point': camera.GetFocalPoint(),
            'view_up': camera.GetViewUp(),
            'view_angle': camera.GetViewAngle()
        }
        
    def restore_initial_camera(self):
        if not self.initial_camera:
            return
            
        camera = self.renderer.GetActiveCamera()
        
        camera.SetPosition(self.initial_camera['position'])
        camera.SetFocalPoint(self.initial_camera['focal_point'])
        camera.SetViewUp(self.initial_camera['view_up'])
        camera.SetViewAngle(self.initial_camera['view_angle'])
        
        self.renderer.ResetCameraClippingRange()
        self.render_window.Render()
        
    def reset_view(self):
        if not self.initial_camera:
            QMessageBox.information(self, "提示", "请先加载图像文件")
            return
            
        self.restore_initial_camera()
        self.statusBar.showMessage("已恢复到初始视角")


def main():
    app = QApplication(sys.argv)
    
    app.setStyle('Fusion')
    
    viewer = MedicalImageViewer()
    viewer.show()
    
    sys.exit(app.exec())


if __name__ == '__main__':
    main()
