package me.efesser.flauncher

import android.content.Context
import android.content.res.Configuration
import android.content.res.Resources
import android.os.Build
import java.util.Locale

/** Reads the language choice saved by the Flutter launcher settings. */
object LauncherLanguage {
    fun resolve(choice: String?, systemLanguage: String?): String {
        if (choice == "es" || choice == "en") return choice
        return if (systemLanguage == "en") "en" else "es"
    }

    @Suppress("DEPRECATION")
    fun getString(context: Context, id: Int): String {
        val choice = context.getSharedPreferences("FlutterSharedPreferences", Context.MODE_PRIVATE)
            .getString("flutter.language", "system")
        val system = Resources.getSystem().configuration
        val systemLanguage = if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.N) {
            system.locales[0].language
        } else {
            system.locale.language
        }
        val configuration = Configuration(context.resources.configuration)
        configuration.setLocale(Locale(resolve(choice, systemLanguage)))
        return context.createConfigurationContext(configuration).getString(id)
    }

}