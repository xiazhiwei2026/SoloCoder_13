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

message(STATUS "Configuring MedicalImageViewer...")
message(STATUS "Build type: ${CMAKE_BUILD_TYPE}")

find_package(Qt5 REQUIRED COMPONENTS Widgets)
if(Qt5_FOUND)
    message(STATUS "Qt5 found: ${Qt5_VERSION}")
    message(STATUS "Qt5 Widgets include dirs: ${Qt5Widgets_INCLUDE_DIRS}")
else()
    message(FATAL_ERROR "Qt5 not found. Please set Qt5_DIR or CMAKE_PREFIX_PATH.")
endif()

set(VTK_REQUIRED_COMPONENTS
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

find_package(VTK REQUIRED COMPONENTS ${VTK_REQUIRED_COMPONENTS})

if(VTK_FOUND)
    message(STATUS "VTK found: ${VTK_VERSION}")
    message(STATUS "VTK include dirs: ${VTK_INCLUDE_DIRS}")
else()
    message(FATAL_ERROR "VTK not found. Please set VTK_DIR or CMAKE_PREFIX_PATH.")
endif()

include(${VTK_USE_FILE})

set(SOURCES
    src/main.cpp
    src/MainWindow.cpp
)

set(HEADERS
    src/MainWindow.h
)

add_executable(${PROJECT_NAME} WIN32 ${SOURCES} ${HEADERS})

target_include_directories(${PROJECT_NAME} PRIVATE
    ${CMAKE_CURRENT_SOURCE_DIR}/src
    ${Qt5Widgets_INCLUDE_DIRS}
    ${VTK_INCLUDE_DIRS}
)

target_compile_definitions(${PROJECT_NAME} PRIVATE
    ${Qt5Widgets_DEFINITIONS}
)

target_link_libraries(${PROJECT_NAME} PRIVATE
    Qt5::Widgets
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
else()
    target_compile_options(${PROJECT_NAME} PRIVATE -Wall -Wextra)
endif()

message(STATUS "Configuration complete!")
message(STATUS "To build, run: cmake --build . --config ${CMAKE_BUILD_TYPE}")
