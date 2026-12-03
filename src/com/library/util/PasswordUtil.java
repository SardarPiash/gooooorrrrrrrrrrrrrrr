package com.library.util;

import java.security.MessageDigest;
import java.security.SecureRandom;

/**
 * Password helper.
 * We never save the real password. We save:
 *   salt = 16 random characters (different for every user)
 *   hash = SHA-256( salt + password ) written as 64 hex characters
 * This is the same as MySQL: SHA2(CONCAT(salt, password), 256)
 */
public class PasswordUtil {

    private static final String CHARACTERS =
            "ABCDEFGHIJKLMNOPQRSTUVWXYZabcdefghijklmnopqrstuvwxyz0123456789";

    /** Makes a random 16 character salt. */
    public static String generateSalt() {
        SecureRandom random = new SecureRandom();
        String salt = "";
        for (int i = 0; i < 16; i++) {
            int index = random.nextInt(CHARACTERS.length());
            salt = salt + CHARACTERS.charAt(index);
        }
        return salt;
    }

    /** Returns SHA-256(salt + password) as a hex string. */
    public static String hashPassword(String salt, String password) {
        try {
            MessageDigest md = MessageDigest.getInstance("SHA-256");
            byte[] bytes = md.digest((salt + password).getBytes("UTF-8"));

            // turn every byte into 2 hex characters
            StringBuilder hex = new StringBuilder();
            for (int i = 0; i < bytes.length; i++) {
                hex.append(String.format("%02x", bytes[i]));
            }
            return hex.toString();
        } catch (Exception e) {
            throw new RuntimeException("Could not hash password", e);
        }
    }

    /** Checks a typed password against the saved salt and hash. */
    public static boolean checkPassword(String password, String salt, String savedHash) {
        String newHash = hashPassword(salt, password);
        return newHash.equals(savedHash);
    }
}
