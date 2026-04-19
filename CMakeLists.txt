cmake_minimum_required(VERSION 3.16)
project(MedicalImageViewer)

set(CMAKE_CXX_STANDARD 17)
set(CMAKE_CXX_STANDARD_REQUIRED ON)
set(CMAKE_AUTOMOC ON)
set(CMAKE_AUTORCC ON)
set(CMAKE_AUTOUIC ON)
set(CMAKE_INCLUDE_CURRENT_DIR ON)

if(NOT CMAKE_BUILD_TYPE)
    set(CMAKE_BUILD_TYPE Release CACHE STRING "Build type" FORCE)
endif()

message(STATUS "========================================")
message(STATUS "MedicalImageViewer Configuration")
message(STATUS "========================================")
message(STATUS "Build type: ${CMAKE_BUILD_TYPE}")
message(STATUS "Generator: ${CMAKE_GENERATOR}")

# Set Qt6 path (for MinGW)
set(Qt6_DIR "D:/QT/6.2.3/mingw_64/lib/cmake/Qt6" CACHE PATH "Qt6 cmake directory")

# Find Qt6
find_package(Qt6 REQUIRED COMPONENTS 
    Core 
    Gui 
    Widgets 
    OpenGL 
    OpenGLWidgets
)

if(Qt6_FOUND)
    message(STATUS "Qt6 found: ${Qt6_VERSION}")
    message(STATUS "Qt6 prefix: ${Qt6_PREFIX_PATH}")
else()
    message(FATAL_ERROR "Qt6 not found. Please set Qt6_DIR correctly.")
endif()

# Find VTK
set(VTK_COMPONENTS
    CommonCore
    CommonDataModel
    CommonExecutionModel
    FiltersGeneral
    IOImage
    ImagingCore
    InteractionStyle
    RenderingCore
    RenderingOpenGL2
    RenderingFreeType
    RenderingVolume
    RenderingVolumeOpenGL2
    GUISupportQt
)

find_package(VTK REQUIRED COMPONENTS ${VTK_COMPONENTS})

if(VTK_FOUND)
    message(STATUS "VTK found: ${VTK_VERSION}")
    message(STATUS "VTK include dirs: ${VTK_INCLUDE_DIRS}")
else()
    message(FATAL_ERROR "VTK not found. Please install VTK with Qt support enabled.")
endif()

include(${VTK_USE_FILE})

set(SOURCES
    src/main.cpp
    src/MainWindow.cpp
)

set(HEADERS
    src/MainWindow.h
)

add_executable(${PROJECT_NAME} ${SOURCES} ${HEADERS})

target_include_directories(${PROJECT_NAME} PRIVATE
    ${CMAKE_CURRENT_SOURCE_DIR}/src
    ${Qt6Core_INCLUDE_DIRS}
    ${Qt6Gui_INCLUDE_DIRS}
    ${Qt6Widgets_INCLUDE_DIRS}
    ${Qt6OpenGL_INCLUDE_DIRS}
    ${Qt6OpenGLWidgets_INCLUDE_DIRS}
    ${VTK_INCLUDE_DIRS}
)

target_link_libraries(${PROJECT_NAME} PRIVATE
    Qt6::Core
    Qt6::Gui
    Qt6::Widgets
    Qt6::OpenGL
    Qt6::OpenGLWidgets
    ${VTK_LIBRARIES}
)

if(VTK_VERSION VERSION_GREATER_EQUAL "8.90")
    vtk_module_autoinit(
        TARGETS ${PROJECT_NAME}
        MODULES ${VTK_LIBRARIES}
    )
endif()

if(MSVC)
    target_compile_options(${PROJECT_NAME} PRIVATE /W3)
    set(CMAKE_EXE_LINKER_FLAGS_RELEASE "${CMAKE_EXE_LINKER_FLAGS_RELEASE} /OPT:REF /OPT:ICF")
    set_target_properties(${PROJECT_NAME} PROPERTIES WIN32_EXECUTABLE TRUE)
else()
    target_compile_options(${PROJECT_NAME} PRIVATE -Wall -Wextra)
endif()

message(STATUS "========================================")
message(STATUS "Configuration Complete!")
message(STATUS "========================================")
message(STATUS "To build, run: cmake --build . --config ${CMAKE_BUILD_TYPE}")
message(STATUS "")
message(STATUS "IMPORTANT: Make sure VTK is compiled with:")
message(STATUS "  - Qt6 support enabled (VTK_GROUP_ENABLE_Qt=YES)")
message(STATUS "  - Same compiler (MinGW or MSVC)")
message(STATUS "  - Same build type (Release/Debug)")
message(STATUS "========================================")
