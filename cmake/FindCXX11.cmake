if(__FIND_CXX11_CMAKE__)
    return()
endif()
set(__FIND_CXX11_CMAKE__ TRUE)

include(CheckCXXCompilerFlag)
enable_language(CXX)

# MSVC supports C++11 by default in recent versions
if(MSVC)
    # Visual Studio 2015 and later support C++11/14 by default
    # Set C++14 standard for MSVC
    set(CMAKE_CXX_STANDARD 14)
    set(CMAKE_CXX_STANDARD_REQUIRED ON)
    set(COMPILER_KNOWS_CXX11 TRUE)
else()
    check_cxx_compiler_flag("-std=c++14" COMPILER_KNOWS_CXX14)
    if(COMPILER_KNOWS_CXX14)
        add_compile_options(-std=c++14)
        set(COMPILER_KNOWS_CXX11 TRUE)
    else()
        check_cxx_compiler_flag("-std=c++11" COMPILER_KNOWS_CXX11)
        if(COMPILER_KNOWS_CXX11)
            add_compile_options(-std=c++11)
        else()
            message(FATAL_ERROR "Your C++ compiler does not support C++11.")
        endif()
    endif()

    # Tested on Mac OS X 10.8.2 with XCode 4.6 Command Line Tools
    # Clang requires this to find the correct c++11 headers
    check_cxx_compiler_flag("-stdlib=libc++" COMPILER_KNOWS_STDLIB)
    if(APPLE AND COMPILER_KNOWS_STDLIB)
        add_compile_options(-stdlib=libc++)
    endif()
endif()
