cmake_minimum_required(VERSION 2.8)

set(CMAKE_DISABLE_SOURCE_CHANGES ON)
set(CMAKE_DISABLE_IN_SOURCE_BUILD ON)

project(tfs)

list(APPEND CMAKE_MODULE_PATH "${CMAKE_CURRENT_SOURCE_DIR}/cmake")

include(cotire)

if(MSVC)
    add_compile_options(/W4 /WX- /EHsc)
    set(CMAKE_CXX_FLAGS_RELEASE "${CMAKE_CXX_FLAGS_RELEASE} /O2")
else()
    add_compile_options(-Wall -Wno-error -pipe -fvisibility=hidden)
    set(CMAKE_CXX_FLAGS_PERFORMANCE "${CMAKE_CXX_FLAGS_RELEASE} -march=native")
    if (CMAKE_COMPILER_IS_GNUCXX)
        add_compile_options(-fno-strict-aliasing)
    endif()
endif()

include(FindCXX11)
include(FindLTO)

# Find packages.
find_package(Crypto++ REQUIRED)
find_package(GMP REQUIRED)
find_package(PugiXML REQUIRED)
find_package(MySQL)
find_package(Threads)

# Selects LuaJIT if user defines or auto-detected
if(DEFINED USE_LUAJIT AND NOT USE_LUAJIT)
    set(FORCE_LUAJIT ${USE_LUAJIT})
else()
    find_package(LuaJIT)
    set(FORCE_LUAJIT ${LuaJIT_FOUND})
endif()
option(USE_LUAJIT "Use LuaJIT" ${FORCE_LUAJIT})

if(FORCE_LUAJIT)
    if(APPLE)
      set(CMAKE_EXE_LINKER_FLAGS "-pagezero_size 10000 -image_base 100000000")
    endif()
else()
    find_package(Lua REQUIRED)
endif()

# Force use of FindBoost.cmake instead of BoostConfig.cmake
set(Boost_NO_BOOST_CMAKE ON)
# Try to find Boost with system, but make it optional if not found
if(MSVC)
    find_package(Boost 1.53.0 COMPONENTS system filesystem iostreams REQUIRED)
else()
    find_package(Boost 1.53.0 COMPONENTS filesystem iostreams REQUIRED)
    find_package(Boost 1.53.0 COMPONENTS system)
    if(NOT Boost_SYSTEM_FOUND)
        message(WARNING "Boost system component not found, trying header-only")
        set(Boost_SYSTEM_FOUND TRUE)
        set(Boost_SYSTEM_LIBRARY "")
    endif()
endif()

add_subdirectory(src)
if(MSVC)
    add_executable(tfs WIN32 ${tfs_SRC})
else()
    add_executable(tfs ${tfs_SRC})
endif()

include_directories(${MYSQL_INCLUDE_DIR} ${LUA_INCLUDE_DIR} ${Boost_INCLUDE_DIRS} ${PUGIXML_INCLUDE_DIR} ${GMP_INCLUDE_DIR} ${Crypto++_INCLUDE_DIR})
target_link_libraries(tfs ${MYSQL_CLIENT_LIBS} ${LUA_LIBRARIES} ${Boost_LIBRARIES} ${Boost_FILESYSTEM_LIBRARY} ${PUGIXML_LIBRARIES} ${GMP_LIBRARIES} ${Crypto++_LIBRARIES} ${CMAKE_THREAD_LIBS_INIT})

set_target_properties(tfs PROPERTIES COTIRE_CXX_PREFIX_HEADER_INIT "src/otpch.h")
set_target_properties(tfs PROPERTIES COTIRE_ADD_UNITY_BUILD FALSE)
cotire(tfs)
