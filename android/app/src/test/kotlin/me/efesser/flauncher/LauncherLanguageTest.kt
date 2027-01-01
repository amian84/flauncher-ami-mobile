package me.efesser.flauncher

import org.junit.Assert.assertEquals
import org.junit.Test

class LauncherLanguageTest {
    @Test
    fun followsSystemAndFallsBackToSpanish() {
        assertEquals("es", LauncherLanguage.resolve("system", "es"))
        assertEquals("en", LauncherLanguage.resolve("system", "en"))
        assertEquals("es", LauncherLanguage.resolve("system", "fr"))
        assertEquals("es", LauncherLanguage.resolve(null, null))
    }

    @Test
    fun explicitChoiceOverridesSystem() {
        assertEquals("en", LauncherLanguage.resolve("en", "es"))
        assertEquals("es", LauncherLanguage.resolve("es", "en"))
    }
}
