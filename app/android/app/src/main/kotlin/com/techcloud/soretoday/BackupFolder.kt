package com.techcloud.soretoday

import android.app.Activity
import android.content.Intent
import android.net.Uri
import android.os.Handler
import android.os.Looper
import android.provider.DocumentsContract
import io.flutter.plugin.common.BinaryMessenger
import io.flutter.plugin.common.MethodChannel
import java.io.IOException
import java.util.concurrent.Executors

// The folder the automatic backup goes to (lib/data/auto_backup/
// backup_folder_access.dart). The lifter picks it once in the system's
// folder picker; the app keeps a lasting permission to it and each backup
// is written over one file there.
class BackupFolder(private val activity: Activity) {
    private var pending: MethodChannel.Result? = null
    private val worker = Executors.newSingleThreadExecutor()
    private val main = Handler(Looper.getMainLooper())

    fun attach(messenger: BinaryMessenger) {
        MethodChannel(messenger, "soretoday/backup_folder").setMethodCallHandler { call, result ->
            when (call.method) {
                "pick" -> pick(result)
                "write" -> {
                    val token = call.argument<String>("token")
                    val name = call.argument<String>("name")
                    val bytes = call.argument<ByteArray>("bytes")
                    if (token == null || name == null || bytes == null) {
                        result.error("bad_args", null, null)
                    } else {
                        worker.execute { write(Uri.parse(token), name, bytes, result) }
                    }
                }
                else -> result.notImplemented()
            }
        }
    }

    private fun pick(result: MethodChannel.Result) {
        if (pending != null) return result.error("busy", null, null)
        pending = result
        val intent = Intent(Intent.ACTION_OPEN_DOCUMENT_TREE).addFlags(
            Intent.FLAG_GRANT_READ_URI_PERMISSION or
                Intent.FLAG_GRANT_WRITE_URI_PERMISSION or
                Intent.FLAG_GRANT_PERSISTABLE_URI_PERMISSION,
        )
        activity.startActivityForResult(intent, REQUEST_CODE)
    }

    /** Takes the picker's answer; `false` when it was not the picker's. */
    fun onActivityResult(requestCode: Int, resultCode: Int, data: Intent?): Boolean {
        if (requestCode != REQUEST_CODE) return false
        val result = pending ?: return true
        pending = null
        val tree = data?.data
        if (resultCode != Activity.RESULT_OK || tree == null) {
            result.success(null)
            return true
        }
        try {
            activity.contentResolver.takePersistableUriPermission(
                tree,
                Intent.FLAG_GRANT_READ_URI_PERMISSION or Intent.FLAG_GRANT_WRITE_URI_PERMISSION,
            )
            result.success(mapOf("token" to tree.toString(), "name" to nameOf(tree)))
        } catch (error: SecurityException) {
            result.error("no_access", error.message, null)
        }
        return true
    }

    private fun write(tree: Uri, name: String, bytes: ByteArray, result: MethodChannel.Result) {
        val held = activity.contentResolver.persistedUriPermissions
            .any { it.uri == tree && it.isWritePermission }
        val outcome: () -> Unit = try {
            if (!held) throw SecurityException("no permission")
            writeOver(tree, name, bytes)
            ({ result.success(null) })
        } catch (error: SecurityException) {
            ({ result.error("no_access", error.message, null) })
        } catch (error: IllegalArgumentException) {
            // The folder is gone.
            ({ result.error("no_access", error.message, null) })
        } catch (error: Exception) {
            ({ result.error("write_failed", error.message, null) })
        }
        main.post(outcome)
    }

    private fun writeOver(tree: Uri, name: String, bytes: ByteArray) {
        val resolver = activity.contentResolver
        val existing = childNamed(tree, name)
        if (existing != null) {
            try {
                resolver.openOutputStream(existing, "wt")?.use { it.write(bytes) }
                    ?: throw IOException("no stream")
                return
            } catch (error: IOException) {
                // A provider without truncation: start the file anew.
                DocumentsContract.deleteDocument(resolver, existing)
            } catch (error: IllegalArgumentException) {
                DocumentsContract.deleteDocument(resolver, existing)
            }
        }
        val folder = DocumentsContract.buildDocumentUriUsingTree(
            tree, DocumentsContract.getTreeDocumentId(tree),
        )
        val created = DocumentsContract.createDocument(resolver, folder, "application/json", name)
            ?: throw IOException("not created")
        resolver.openOutputStream(created, "w")?.use { it.write(bytes) }
            ?: throw IOException("no stream")
    }

    private fun childNamed(tree: Uri, name: String): Uri? {
        val children = DocumentsContract.buildChildDocumentsUriUsingTree(
            tree, DocumentsContract.getTreeDocumentId(tree),
        )
        val columns = arrayOf(
            DocumentsContract.Document.COLUMN_DOCUMENT_ID,
            DocumentsContract.Document.COLUMN_DISPLAY_NAME,
        )
        activity.contentResolver.query(children, columns, null, null, null)?.use { rows ->
            while (rows.moveToNext()) {
                if (rows.getString(1) == name) {
                    return DocumentsContract.buildDocumentUriUsingTree(tree, rows.getString(0))
                }
            }
        }
        return null
    }

    private fun nameOf(tree: Uri): String {
        val folder = DocumentsContract.buildDocumentUriUsingTree(
            tree, DocumentsContract.getTreeDocumentId(tree),
        )
        val columns = arrayOf(DocumentsContract.Document.COLUMN_DISPLAY_NAME)
        return try {
            activity.contentResolver.query(folder, columns, null, null, null)?.use { rows ->
                if (rows.moveToFirst()) rows.getString(0) else null
            } ?: ""
        } catch (error: Exception) {
            ""
        }
    }

    private companion object {
        const val REQUEST_CODE = 0x5B4C
    }
}
