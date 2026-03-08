qt_add_executable(desktop
    main.cpp
)

target_link_libraries(desktop
    PRIVATE
        Qt6::Widgets
        core
)
