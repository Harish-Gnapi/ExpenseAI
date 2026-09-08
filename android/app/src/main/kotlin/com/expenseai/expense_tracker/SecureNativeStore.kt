package com.expenseai.expense_tracker

import android.content.Context
import android.security.keystore.KeyGenParameterSpec
import android.security.keystore.KeyProperties
import android.util.AtomicFile
import java.io.File
import java.security.KeyStore
import javax.crypto.Cipher
import javax.crypto.KeyGenerator
import javax.crypto.SecretKey
import javax.crypto.spec.GCMParameterSpec
import org.json.JSONObject

object SecureNativeStore {
    private fun key(context: Context): SecretKey {
        val store=KeyStore.getInstance("AndroidKeyStore").apply { load(null) }
        val existing=store.getKey("expenseai_native_v1",null)
        if (existing != null) return existing as SecretKey
        check(File(context.noBackupFilesDir,"expenseai_native").listFiles().isNullOrEmpty()) { "key_unavailable" }
        val generator=KeyGenerator.getInstance("AES","AndroidKeyStore")
        generator.init(KeyGenParameterSpec.Builder("expenseai_native_v1",KeyProperties.PURPOSE_ENCRYPT or KeyProperties.PURPOSE_DECRYPT)
            .setBlockModes("GCM").setEncryptionPaddings("NoPadding").setKeySize(256).build())
        return generator.generateKey()
    }
    private fun file(context: Context,name: String): AtomicFile {
        require(name.matches(Regex("[a-zA-Z0-9_-]+")))
        val dir=File(context.noBackupFilesDir,"expenseai_native").apply { mkdirs() }
        return AtomicFile(File(dir,name))
    }
    @Synchronized fun read(context: Context,name: String): JSONObject {
        val f=file(context,name)
        if (!f.baseFile.exists()) return JSONObject()
        val bytes=f.openRead().use { it.readBytes() }
        require(bytes.size>=28)
        val cipher=Cipher.getInstance("AES/GCM/NoPadding")
        cipher.init(Cipher.DECRYPT_MODE,key(context),GCMParameterSpec(128,bytes.copyOfRange(0,12)))
        cipher.updateAAD(name.toByteArray(Charsets.UTF_8))
        return JSONObject(String(cipher.doFinal(bytes.copyOfRange(12,bytes.size)),Charsets.UTF_8))
    }
    @Synchronized fun write(context: Context,name: String,value: JSONObject) {
        val cipher=Cipher.getInstance("AES/GCM/NoPadding")
        cipher.init(Cipher.ENCRYPT_MODE,key(context))
        cipher.updateAAD(name.toByteArray(Charsets.UTF_8))
        val bytes=cipher.iv+cipher.doFinal(value.toString().toByteArray(Charsets.UTF_8))
        val f=file(context,name)
        val stream=f.startWrite()
        try { stream.write(bytes); f.finishWrite(stream) }
        catch (e: Exception) { f.failWrite(stream); throw e }
    }
}
