set(SOURCE_PATH "C:/dev/Projects/mrcal")

vcpkg_from_github(
    OUT_SOURCE_PATH MRGINGHAM_SRC
    REPO dkogan/mrgingham
    REF 539f00c79177940658f5e3ee9fdeff2ff4a9e5ec
    SHA512 5d239af741f9809ffefecc1a24c3336790198c8693ea41fe3c48366f775662b3d89bdc7cb98f7778c0cf87956e48feeb9d09a1a9c9050461a8e7624f5662f223
    HEAD_REF master
)

file(COPY "${CMAKE_CURRENT_LIST_DIR}/mrgingham-CMakeLists.txt" DESTINATION "${MRGINGHAM_SRC}")
file(RENAME "${MRGINGHAM_SRC}/mrgingham-CMakeLists.txt" "${MRGINGHAM_SRC}/CMakeLists.txt")
file(COPY "${CMAKE_CURRENT_LIST_DIR}/msvc-attribute.h" DESTINATION "${MRGINGHAM_SRC}")

vcpkg_replace_string("${MRGINGHAM_SRC}/find_grid.cc"
[=[
    int horizontal_rows[gridn];
    int vertical_left, vertical_right;]=]
[=[
    std::vector<int> horizontal_rows(static_cast<std::size_t>(gridn));
    int vertical_left, vertical_right;]=])
vcpkg_replace_string("${MRGINGHAM_SRC}/find_grid.cc"
[=[
    unsigned int vertical_left_points [gridn];
    unsigned int vertical_right_points[gridn];
    get_candidate_points( vertical_left_points,  &sequence_candidates[vertical_left ], points, gridn );
    get_candidate_points( vertical_right_points, &sequence_candidates[vertical_right], points, gridn );]=]
[=[
    std::vector<unsigned int> vertical_left_points(static_cast<std::size_t>(gridn));
    std::vector<unsigned int> vertical_right_points(static_cast<std::size_t>(gridn));
    get_candidate_points( vertical_left_points.data(),  &sequence_candidates[vertical_left ], points, gridn );
    get_candidate_points( vertical_right_points.data(), &sequence_candidates[vertical_right], points, gridn );]=])

vcpkg_cmake_configure(SOURCE_PATH "${MRGINGHAM_SRC}")
vcpkg_cmake_install()
vcpkg_cmake_config_fixup(PACKAGE_NAME mrgingham CONFIG_PATH share/mrgingham)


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
