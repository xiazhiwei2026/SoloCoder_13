#include "MainWindow.h"
#include <vtkAutoInit.h>

VTK_MODULE_INIT(vtkRenderingOpenGL2);
VTK_MODULE_INIT(vtkInteractionStyle);
VTK_MODULE_INIT(vtkRenderingVolumeOpenGL2);
VTK_MODULE_INIT(vtkRenderingFreeType);

MainWindow::MainWindow(QWidget *parent)
    : QMainWindow(parent)
    , cameraInitialized(false)
    , currentFilePath("")
{
    setupUI();
    setupVTK();
}

MainWindow::~MainWindow()
{
}

void MainWindow::setupUI()
{
    centralWidget = new QWidget(this);
    setCentralWidget(centralWidget);
    
    mainLayout = new QVBoxLayout(centralWidget);
    
    buttonLayout = new QHBoxLayout();
    
    openButton = new QPushButton("打开文件", this);
    openButton->setMinimumSize(100, 35);
    connect(openButton, &QPushButton::clicked, this, &MainWindow::openFile);
    
    resetButton = new QPushButton("还原", this);
    resetButton->setMinimumSize(100, 35);
    connect(resetButton, &QPushButton::clicked, this, &MainWindow::resetView);
    
    buttonLayout->addWidget(openButton);
    buttonLayout->addWidget(resetButton);
    buttonLayout->addStretch();
    
    mainLayout->addLayout(buttonLayout);
    
    vtkWidget = new QVTKOpenGLNativeWidget(this);
    mainLayout->addWidget(vtkWidget);
    
    statusBar()->showMessage("就绪 - 请打开一个NIfTI文件 (.nii.gz)");
    
    QMenu *fileMenu = menuBar()->addMenu("文件");
    QAction *openAction = fileMenu->addAction("打开");
    connect(openAction, &QAction::triggered, this, &MainWindow::openFile);
    
    QAction *exitAction = fileMenu->addAction("退出");
    connect(exitAction, &QAction::triggered, this, &QMainWindow::close);
}

void MainWindow::setupVTK()
{
    renderWindow = vtkSmartPointer<vtkGenericOpenGLRenderWindow>::New();
    vtkWidget->SetRenderWindow(renderWindow);
    
    renderer = vtkSmartPointer<vtkRenderer>::New();
    renderer->SetBackground(0.1, 0.2, 0.3);
    renderWindow->AddRenderer(renderer);
    
    interactor = vtkWidget->GetInteractor();
    interactorStyle = vtkSmartPointer<vtkInteractorStyleTrackballCamera>::New();
    interactor->SetInteractorStyle(interactorStyle);
    
    axesActor = vtkSmartPointer<vtkAxesActor>::New();
    orientationWidget = vtkSmartPointer<vtkOrientationMarkerWidget>::New();
    orientationWidget->SetOutlineColor(0.9300, 0.5700, 0.1300);
    orientationWidget->SetOrientationMarker(axesActor);
    orientationWidget->SetInteractor(interactor);
    orientationWidget->SetViewport(0.0, 0.0, 0.2, 0.2);
    orientationWidget->SetEnabled(1);
    orientationWidget->InteractiveOn();
    
    renderWindow->Render();
}

void MainWindow::openFile()
{
    QString filePath = QFileDialog::getOpenFileName(
        this,
        "选择NIfTI文件",
        "",
        "NIfTI文件 (*.nii *.nii.gz);;所有文件 (*.*)"
    );
    
    if (filePath.isEmpty()) {
        return;
    }
    
    loadNiftiFile(filePath);
}

void MainWindow::loadNiftiFile(const QString &filePath)
{
    try {
        niftiReader = vtkSmartPointer<vtkNIFTIImageReader>::New();
        niftiReader->SetFileName(filePath.toStdString().c_str());
        niftiReader->Update();
        
        vtkSmartPointer<vtkImageData> imageData = niftiReader->GetOutput();
        if (!imageData) {
            QMessageBox::critical(this, "错误", "无法读取图像数据");
            statusBar()->showMessage("错误：无法读取图像数据");
            return;
        }
        
        int dimensions[3];
        imageData->GetDimensions(dimensions);
        double spacing[3];
        imageData->GetSpacing(spacing);
        double origin[3];
        imageData->GetOrigin(origin);
        
        QString info = QString("图像尺寸: %1 x %2 x %3, 体素大小: %4 x %5 x %6")
                          .arg(dimensions[0])
                          .arg(dimensions[1])
                          .arg(dimensions[2])
                          .arg(spacing[0])
                          .arg(spacing[1])
                          .arg(spacing[2]);
        
        statusBar()->showMessage(info);
        currentFilePath = filePath;
        
        setupVolumeRendering(imageData);
        
    } catch (std::exception &e) {
        QMessageBox::critical(this, "错误", QString("加载文件时出错: %1").arg(e.what()));
        statusBar()->showMessage("错误：加载文件失败");
    }
}

void MainWindow::setupVolumeRendering(vtkSmartPointer<vtkImageData> imageData)
{
    double range[2];
    imageData->GetScalarRange(range);
    double minValue = range[0];
    double maxValue = range[1];
    
    colorTransferFunction = vtkSmartPointer<vtkColorTransferFunction>::New();
    colorTransferFunction->AddRGBPoint(minValue, 0.0, 0.0, 0.0);
    colorTransferFunction->AddRGBPoint(minValue + (maxValue - minValue) * 0.25, 0.3, 0.2, 0.1);
    colorTransferFunction->AddRGBPoint(minValue + (maxValue - minValue) * 0.5, 0.6, 0.4, 0.2);
    colorTransferFunction->AddRGBPoint(minValue + (maxValue - minValue) * 0.75, 0.8, 0.6, 0.4);
    colorTransferFunction->AddRGBPoint(maxValue, 1.0, 1.0, 1.0);
    
    opacityTransferFunction = vtkSmartPointer<vtkPiecewiseFunction>::New();
    opacityTransferFunction->AddPoint(minValue, 0.0);
    opacityTransferFunction->AddPoint(minValue + (maxValue - minValue) * 0.3, 0.0);
    opacityTransferFunction->AddPoint(minValue + (maxValue - minValue) * 0.5, 0.1);
    opacityTransferFunction->AddPoint(minValue + (maxValue - minValue) * 0.7, 0.3);
    opacityTransferFunction->AddPoint(maxValue, 0.8);
    
    gradientOpacity = vtkSmartPointer<vtkPiecewiseFunction>::New();
    gradientOpacity->AddPoint(0.0, 0.0);
    gradientOpacity->AddPoint(90.0, 0.5);
    gradientOpacity->AddPoint(100.0, 1.0);
    
    volumeProperty = vtkSmartPointer<vtkVolumeProperty>::New();
    volumeProperty->SetColor(colorTransferFunction);
    volumeProperty->SetScalarOpacity(opacityTransferFunction);
    volumeProperty->SetGradientOpacity(gradientOpacity);
    volumeProperty->ShadeOn();
    volumeProperty->SetInterpolationTypeToLinear();
    volumeProperty->SetAmbient(0.4);
    volumeProperty->SetDiffuse(0.6);
    volumeProperty->SetSpecular(0.2);
    
    vtkSmartPointer<vtkVolumeRayCastCompositeFunction> compositeFunction = 
        vtkSmartPointer<vtkVolumeRayCastCompositeFunction>::New();
    
    volumeMapper = vtkSmartPointer<vtkVolumeRayCastMapper>::New();
    volumeMapper->SetInputData(imageData);
    volumeMapper->SetVolumeRayCastFunction(compositeFunction);
    volumeMapper->SetSampleDistance(1.0);
    
    if (volume) {
        renderer->RemoveVolume(volume);
    }
    
    volume = vtkSmartPointer<vtkVolume>::New();
    volume->SetMapper(volumeMapper);
    volume->SetProperty(volumeProperty);
    
    renderer->AddVolume(volume);
    renderer->ResetCamera();
    
    saveInitialCamera();
    
    renderWindow->Render();
}

void MainWindow::saveInitialCamera()
{
    vtkSmartPointer<vtkCamera> camera = renderer->GetActiveCamera();
    
    camera->GetPosition(initialPosition);
    camera->GetFocalPoint(initialFocalPoint);
    camera->GetViewUp(initialViewUp);
    initialViewAngle = camera->GetViewAngle();
    
    cameraInitialized = true;
}

void MainWindow::restoreInitialCamera()
{
    if (!cameraInitialized) {
        return;
    }
    
    vtkSmartPointer<vtkCamera> camera = renderer->GetActiveCamera();
    
    camera->SetPosition(initialPosition);
    camera->SetFocalPoint(initialFocalPoint);
    camera->SetViewUp(initialViewUp);
    camera->SetViewAngle(initialViewAngle);
    
    renderer->ResetCameraClippingRange();
    renderWindow->Render();
}

void MainWindow::resetView()
{
    if (!cameraInitialized) {
        QMessageBox::information(this, "提示", "请先加载图像文件");
        return;
    }
    
    restoreInitialCamera();
    statusBar()->showMessage("已恢复到初始视角");
}
