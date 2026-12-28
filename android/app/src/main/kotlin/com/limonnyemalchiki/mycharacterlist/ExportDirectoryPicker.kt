package com.limonnyemalchiki.mycharacterlist

import android.app.Activity
import android.content.ActivityNotFoundException
import android.content.Intent
import android.net.Uri
import android.os.Build
import android.os.Environment
import android.provider.DocumentsContract
import io.flutter.plugin.common.MethodCall
import io.flutter.plugin.common.MethodChannel
import java.io.File

/** Lets the user pick an export folder, starting from Downloads/MyCharacterList. */
class ExportDirectoryPicker(private val activity: Activity) : MethodChannel.MethodCallHandler {
    private var pendingResult: MethodChannel.Result? = null

    @Suppress("DEPRECATION")
    private val defaultDirectory: File
        get() = File(
            Environment.getExternalStoragePublicDirectory(Environment.DIRECTORY_DOWNLOADS),
            EXPORT_FOLDER_NAME,
        )

    override fun onMethodCall(call: MethodCall, result: MethodChannel.Result) {
        when (call.method) {
            "pickDirectory" -> pickDirectory(result)
            else -> result.notImplemented()
        }
    }

    private fun pickDirectory(result: MethodChannel.Result) {
        if (pendingResult != null) {
            result.error("ALREADY_ACTIVE", "The folder picker is already open.", null)
            return
        }

        val intent = Intent(Intent.ACTION_OPEN_DOCUMENT_TREE)
        if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.O) {
            // Android 11+ does not allow picking Downloads itself, only a folder inside it.
            val hasDefaultDirectory = defaultDirectory.isDirectory || defaultDirectory.mkdirs()
            val initialPath = if (hasDefaultDirectory) {
                "${Environment.DIRECTORY_DOWNLOADS}/$EXPORT_FOLDER_NAME"
            } else {
                Environment.DIRECTORY_DOWNLOADS
            }
            intent.putExtra(
                DocumentsContract.EXTRA_INITIAL_URI,
                DocumentsContract.buildDocumentUri(STORAGE_AUTHORITY, "$PRIMARY_VOLUME:$initialPath"),
            )
        }

        pendingResult = result
        try {
            @Suppress("DEPRECATION")
            activity.startActivityForResult(intent, REQUEST_CODE)
        } catch (error: ActivityNotFoundException) {
            pendingResult = null
            deleteDefaultDirectoryIfEmpty()
            result.error("PICKER_UNAVAILABLE", "Could not open the folder picker.", null)
        }
    }

    /** Returns true when the result belongs to this picker. */
    fun onActivityResult(requestCode: Int, resultCode: Int, data: Intent?): Boolean {
        if (requestCode != REQUEST_CODE) {
            return false
        }

        val result = pendingResult
        pendingResult = null

        val uri = if (resultCode == Activity.RESULT_OK) data?.data else null
        val path = uri?.let(::resolvePath)
        if (path != defaultDirectory.path) {
            deleteDefaultDirectoryIfEmpty()
        }

        if (uri != null && path == null) {
            result?.error("UNSUPPORTED_FOLDER", "This folder is not supported.", null)
        } else {
            result?.success(path)
        }
        return true
    }

    /** File.delete() never removes a folder that has files in it. */
    private fun deleteDefaultDirectoryIfEmpty() {
        defaultDirectory.delete()
    }

    /** Document ids look like "primary:Download/Folder" or "1A2B-3C4D:Folder". */
    @Suppress("DEPRECATION")
    private fun resolvePath(treeUri: Uri): String? {
        if (treeUri.authority != STORAGE_AUTHORITY) {
            return null
        }

        val documentId = DocumentsContract.getTreeDocumentId(treeUri)
        val volume = documentId.substringBefore(':')
        val relativePath = documentId.substringAfter(':', "")
        val root = when (volume) {
            PRIMARY_VOLUME -> Environment.getExternalStorageDirectory()
            HOME_VOLUME -> Environment.getExternalStoragePublicDirectory(
                Environment.DIRECTORY_DOCUMENTS,
            )
            else -> File("/storage/$volume")
        }
        return if (relativePath.isEmpty()) root.path else File(root, relativePath).path
    }

    companion object {
        const val CHANNEL_NAME = "com.limonnyemalchiki.mycharacterlist/export_directory"
        private const val EXPORT_FOLDER_NAME = "MyCharacterList"
        private const val STORAGE_AUTHORITY = "com.android.externalstorage.documents"
        private const val PRIMARY_VOLUME = "primary"
        private const val HOME_VOLUME = "home"
        private const val REQUEST_CODE = 48213
    }
}
