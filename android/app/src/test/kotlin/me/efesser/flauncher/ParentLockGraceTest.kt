/*
 * FLauncher
 * Copyright (C) 2021  Étienne Fesser
 *
 * This program is free software: you can redistribute it and/or modify
 * it under the terms of the GNU General Public License as published by
 * the Free Software Foundation, either version 3 of the License, or
 * (at your option) any later version.
 *
 * This program is distributed in the hope that it will be useful,
 * but WITHOUT ANY WARRANTY; without even the implied warranty of
 * MERCHANTABILITY or FITNESS FOR A PARTICULAR PURPOSE.  See the
 * GNU General Public License for more details.
 *
 * You should have received a copy of the GNU General Public License
 * along with this program.  If not, see <https://www.gnu.org/licenses/>.
 */

package me.efesser.flauncher

import org.junit.Assert.assertEquals
import org.junit.Assert.assertFalse
import org.junit.Assert.assertTrue
import org.junit.Test

class ParentLockGraceTest {
    private val play = "com.android.vending"

    @Test
    fun defaultsToFiveMinutes() {
        assertEquals(300, ParentLockStore.DEFAULT_UNLOCK_SECONDS)
        assertEquals(300000L, ParentLockStore.remainingMs(1000L, 1000L, ParentLockStore.DEFAULT_UNLOCK_SECONDS))
    }

    @Test
    fun expiresExactlyAfterConfiguredSeconds() {
        val start = 10000L
        assertTrue(ParentLockStore.graceValid(play, start, play, start, 15000L))
        assertTrue(ParentLockStore.graceValid(play, start, play, start + 14999L, 15000L))
        assertFalse(ParentLockStore.graceValid(play, start, play, start + 15000L, 15000L))
        assertFalse(ParentLockStore.graceValid(play, start, play, start + 20000L, 15000L))
        assertEquals(5000L, ParentLockStore.remainingMs(start, start + 10000L, 15))
        assertEquals(0L, ParentLockStore.remainingMs(start, start + 15000L, 15))
    }

    @Test
    fun onlyUnlocksTheSameApp() {
        assertFalse(ParentLockStore.graceValid(play, 0L, "com.android.settings", 1L, 1000L))
        assertFalse(ParentLockStore.graceValid(null, 0L, play, 1L, 1000L))
        assertFalse(ParentLockStore.graceValid(play, 0L, null, 1L, 1000L))
        assertFalse(ParentLockStore.graceValid(play, 100L, play, 99L, 1000L))
    }

    @Test
    fun zeroGivesNoTimedGrace() {
        assertFalse(ParentLockStore.graceValid(play, 100L, play, 100L, 0L))
        assertEquals(0L, ParentLockStore.remainingMs(100L, 100L, 0))
        assertFalse(LockGrace.allowsLaunch(play, 0))
    }

    @Test
    fun validatesAllowedRange() {
        assertFalse(ParentLockStore.validUnlockSeconds(-1L))
        assertTrue(ParentLockStore.validUnlockSeconds(0L))
        assertTrue(ParentLockStore.validUnlockSeconds(1L))
        assertTrue(ParentLockStore.validUnlockSeconds(300L))
        assertTrue(ParentLockStore.validUnlockSeconds(86400L))
        assertFalse(ParentLockStore.validUnlockSeconds(86401L))
        assertFalse(ParentLockStore.validUnlockSeconds(Long.MAX_VALUE))
        assertEquals(86400000L, ParentLockStore.remainingMs(0L, 0L, 86400))
    }
}
