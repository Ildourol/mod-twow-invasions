# Optional CMake hooks for mod-twow-invasions.
#
# Source files under src/ are discovered automatically, conf/*.conf.dist files are copied
# automatically, and Addmod_twow_invasionsScripts() is invoked by the generated module loader.
#
# This file is included twice:
#   TORTOISE_MODULE_CMAKE_PHASE=DISCOVERY
#   TORTOISE_MODULE_CMAKE_PHASE=POST_TARGETS

if(TORTOISE_MODULE_CMAKE_PHASE STREQUAL "POST_TARGETS")

  set(TORTOISE_INVASIONS_TARGET "")
  if(TORTOISE_CURRENT_MODULE_LINKAGE STREQUAL "static")
    if(TARGET modules)
      set(TORTOISE_INVASIONS_TARGET modules)
    endif()
  elseif(TORTOISE_CURRENT_MODULE_LINKAGE STREQUAL "dynamic")
    GetModuleProjectName("${TORTOISE_CURRENT_MODULE}" INVASIONS_MODULE_TARGET)
    if(INVASIONS_MODULE_TARGET AND TARGET "${INVASIONS_MODULE_TARGET}")
      set(TORTOISE_INVASIONS_TARGET "${INVASIONS_MODULE_TARGET}")
    endif()
  endif()

  if(TORTOISE_INVASIONS_TARGET)
    GetPathToModuleSource("${TORTOISE_CURRENT_MODULE}" _inv_source_dir)
    CollectModuleSourceFiles("${_inv_source_dir}" _inv_module_sources)

    # -------------------------------------------------------------------------
    # Discover TortoiseBots (Native Modular Companion Engine for tortoise-wow)
    # -------------------------------------------------------------------------
    set(TORTOISEBOTS_FOUND FALSE)
    if(NOT DEFINED MODULE_TORTOISEBOTS OR NOT "${MODULE_TORTOISEBOTS}" STREQUAL "disabled")
      set(TORTOISEBOTS_SEARCH_PATHS
        "${CMAKE_SOURCE_DIR}/modules/TortoiseBots"
        "${CMAKE_SOURCE_DIR}/../TortoiseBots"
        "${CMAKE_CURRENT_LIST_DIR}/../TortoiseBots"
      )
      foreach(SEARCH_PATH ${TORTOISEBOTS_SEARCH_PATHS})
        if(EXISTS "${SEARCH_PATH}/runtime/BotManager.h")
          set(TORTOISEBOTS_ROOT "${SEARCH_PATH}")
          set(TORTOISEBOTS_FOUND TRUE)
          break()
        endif()
      endforeach()
    endif()

    if(_inv_module_sources)
      # Scope module-only definitions and include paths to this module's sources.
      # Never touch the shared `modules` target: other modules test
      # `#if defined(HAVE_TORTOISEBOTS)`, so defining it there changes their build.
      if(TORTOISEBOTS_FOUND)
        message(STATUS "mod-twow-invasions: Discovered TortoiseBots at ${TORTOISEBOTS_ROOT}")
        set(_inv_compile_definitions
          "HAVE_TORTOISEBOTS=1"
          "MANGOSBOT_ZERO=1"
          "CMANGOS=1")
        set(_inv_module_include_dirs
          "${TORTOISEBOTS_ROOT}"
          "${TORTOISEBOTS_ROOT}/ai"
          "${TORTOISEBOTS_ROOT}/ai/playerbot"
          "${TORTOISEBOTS_ROOT}/ai/playerbot/strategy"
          "${TORTOISEBOTS_ROOT}/ai/playerbot/strategy/actions"
          "${TORTOISEBOTS_ROOT}/ai/playerbot/strategy/triggers"
          "${TORTOISEBOTS_ROOT}/ai/playerbot/strategy/values"
          "${TORTOISEBOTS_ROOT}/host"
          "${TORTOISEBOTS_ROOT}/runtime")
        set_source_files_properties(${_inv_module_sources} PROPERTIES
          COMPILE_DEFINITIONS "${_inv_compile_definitions}"
          INCLUDE_DIRECTORIES "${_inv_module_include_dirs}")
      endif()
    endif()

    target_compile_features("${TORTOISE_INVASIONS_TARGET}" PRIVATE cxx_std_17)

    unset(TORTOISE_INVASIONS_TARGET)
    unset(INVASIONS_MODULE_TARGET)
    unset(_inv_source_dir)
    unset(_inv_module_sources)
    unset(_inv_compile_definitions)
    unset(_inv_module_include_dirs)
    unset(TORTOISEBOTS_FOUND)
    unset(TORTOISEBOTS_ROOT)
    unset(TORTOISEBOTS_SEARCH_PATHS)
    unset(SEARCH_PATH)
  endif()

endif()
