package com.library.util;

/**
 * Small helper methods to check form input on the server side.
 */
public class Validator {

    /** true if the text is null or only spaces */
    public static boolean isEmpty(String text) {
        return text == null || text.trim().length() == 0;
    }

    /** very simple e-mail check: something@something.something */
    public static boolean isValidEmail(String email) {
        if (isEmpty(email)) {
            return false;
        }
        return email.trim().matches("^[\\w.+-]+@[\\w-]+(\\.[\\w-]+)+$");
    }

    /** true if the text is a whole number like 12 */
    public static boolean isInteger(String text) {
        if (isEmpty(text)) {
            return false;
        }
        try {
            Integer.parseInt(text.trim());
            return true;
        } catch (NumberFormatException e) {
            return false;
        }
    }

    /** returns the number, or 0 if the text is not a number */
    public static int toInt(String text) {
        if (isInteger(text)) {
            return Integer.parseInt(text.trim());
        }
        return 0;
    }

    /** returns trimmed text, or "" for null (so we never get NullPointerException) */
    public static String clean(String text) {
        if (text == null) {
            return "";
        }
        return text.trim();
    }
}
