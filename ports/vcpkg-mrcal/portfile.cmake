set(SOURCE_PATH "C:/dev/Projects/mrcal")

vcpkg_check_features(OUT_FEATURE_OPTIONS FEATURE_OPTIONS
    FEATURES
        cli MRCAL_BUILD_CLI
        stereo MRCAL_WITH_LIBELAS
        python MRCAL_BUILD_PYTHON
)

vcpkg_cmake_configure(
    SOURCE_PATH "${SOURCE_PATH}"
    OPTIONS
        ${FEATURE_OPTIONS}
        -DMRCAL_REQUIRE_DEPS=ON
        -DMRCAL_BUILD_TESTS=OFF
)
vcpkg_cmake_install()
vcpkg_copy_pdbs()
vcpkg_cmake_config_fixup(PACKAGE_NAME vcpkg-mrcal CONFIG_PATH lib/cmake/vcpkg-mrcal)

if("cli" IN_LIST FEATURES)
    vcpkg_copy_tools(TOOL_NAMES mrcal AUTO_CLEAN)
    set(MRCAL_TOOL_NAMES
        mrcal-calibrate-cameras mrcal-convert-lensmodel mrcal-cull-corners
        mrcal-from-cahvor mrcal-from-kalibr mrcal-from-ros mrcal-graft-models
        mrcal-is-within-valid-intrinsics-region mrcal-report-fov mrcal-reproject-image
        mrcal-reproject-points mrcal-rotate-corners mrcal-show-distortion-off-pinhole
        mrcal-show-geometry mrcal-show-model-resolution mrcal-show-projection-diff
        mrcal-show-projection-uncertainty mrcal-show-residuals
        mrcal-show-residuals-board-observation mrcal-show-splined-model-correction
        mrcal-show-stereo-pair-diff mrcal-show-valid-intrinsics-region mrcal-stereo
        mrcal-to-cahvor mrcal-to-kalibr mrcal-triangulate)
    set(MRCAL_EXE "${CURRENT_PACKAGES_DIR}/tools/${PORT}/mrcal${VCPKG_TARGET_EXECUTABLE_SUFFIX}")
    foreach(tool IN LISTS MRCAL_TOOL_NAMES)
        if(EXISTS "${MRCAL_EXE}")
            configure_file("${MRCAL_EXE}" "${CURRENT_PACKAGES_DIR}/tools/${PORT}/${tool}${VCPKG_TARGET_EXECUTABLE_SUFFIX}" COPYONLY)
        endif()
    endforeach()
endif()

file(REMOVE_RECURSE "${CURRENT_PACKAGES_DIR}/debug/include")
file(REMOVE_RECURSE "${CURRENT_PACKAGES_DIR}/debug/share")

vcpkg_install_copyright(FILE_LIST "${CMAKE_CURRENT_LIST_DIR}/copyright")
