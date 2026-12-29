# Map Chromium include paths to the existing dependency checkouts without copying them per ABI.
function(telegram_create_directory_shim source destination)
    if(NOT IS_DIRECTORY "${source}")
        message(FATAL_ERROR "WebRTC dependency directory is missing: ${source}")
    endif()
    if(EXISTS "${destination}")
        return()
    endif()

    get_filename_component(parent "${destination}" DIRECTORY)
    file(MAKE_DIRECTORY "${parent}")
    if(CMAKE_HOST_WIN32)
        # Directory junctions work for local paths without SeCreateSymbolicLinkPrivilege.
        file(TO_NATIVE_PATH "${source}" native_source)
        file(TO_NATIVE_PATH "${destination}" native_destination)
        execute_process(
            COMMAND cmd /c mklink /J "${native_destination}" "${native_source}"
            RESULT_VARIABLE link_result
            OUTPUT_VARIABLE link_output
            ERROR_VARIABLE link_error)
        if(NOT link_result EQUAL 0)
            message(FATAL_ERROR "Cannot create WebRTC directory junction ${destination}: ${link_output}${link_error}")
        endif()
    else()
        file(CREATE_LINK "${source}" "${destination}" SYMBOLIC)
    endif()
endfunction()
