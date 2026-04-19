#include <QApplication>
#include "MainWindow.h"

int main(int argc, char *argv[])
{
    QApplication app(argc, argv);
    
    MainWindow window;
    window.setWindowTitle("医学3D影像查看器");
    window.resize(1200, 800);
    window.show();
    
    return app.exec();
}
