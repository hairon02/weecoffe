add_library(core
    domain/User.cpp
    domain/Product.h domain/Product.cpp
    infrastructure/database/Database.h infrastructure/database/Database.cpp
)
target_include_directories(core PUBLIC ${CMAKE_CURRENT_SOURCE_DIR})
find_package(Qt6 REQUIRED COMPONENTS Core Sql)

target_link_libraries(core
    PUBLIC
        Qt6::Core
        Qt6::Sql
)
