#!/bin/sh

if [[ "${target_platform}" == linux-* ]]; then
    # Compiler activation can pass bare binutils names in CMAKE_ARGS.
    # Resolve them before CMake turns them into paths in the build directory.
    CMAKE_ARGS="${CMAKE_ARGS} -DCMAKE_AR:FILEPATH=$(command -v "${AR}")"
    CMAKE_ARGS="${CMAKE_ARGS} -DCMAKE_RANLIB:FILEPATH=$(command -v "${RANLIB}")"
fi

if [[ "${target_platform}" == osx-* ]]; then
    # See https://conda-forge.org/docs/maintainer/knowledge_base.html#newer-c-features-with-old-sdk
    CXXFLAGS="${CXXFLAGS} -D_LIBCPP_DISABLE_AVAILABILITY"
fi

cd ${SRC_DIR}/src/guis

rm -rf build
mkdir build
cd build

cmake ${CMAKE_ARGS} -GNinja .. \
    -DCMAKE_BUILD_TYPE=Release \
    -DBUILD_SHARED_LIBS:BOOL=ON \
    -DYARP_DISABLE_MACOS_BUNDLES:BOOL=ON \
    -DCMAKE_REQUIRE_FIND_PACKAGE_OpenCV:BOOL=ON \
    -DCMAKE_REQUIRE_FIND_PACKAGE_Graphviz:BOOL=ON

cmake --build . --config Release
cmake --build . --config Release --target install
