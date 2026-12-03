package com.library.servlet;

import jakarta.servlet.annotation.WebServlet;
import jakarta.servlet.http.HttpServlet;
import jakarta.servlet.http.HttpServletRequest;
import jakarta.servlet.http.HttpServletResponse;

import java.io.BufferedReader;
import java.io.File;
import java.io.FileInputStream;
import java.io.IOException;
import java.io.InputStream;
import java.io.InputStreamReader;
import java.io.PrintWriter;
import java.util.LinkedList;
import java.util.Properties;

/**
 * Sends the last lines of a log file as plain text.
 * The hidden help page (lms-help-x7q9k2m4.html) calls this every few seconds.
 *
 *   ?source=setup     -> logs/auto-setup.log in the project folder
 *   ?source=catalina  -> newest Tomcat catalina.*.log
 *   ?source=app       -> newest Tomcat localhost.*.log (errors from this app)
 */
@WebServlet("/lms-help-x7q9k2m4/logs")
public class LogViewerServlet extends HttpServlet {

    private static final int MAX_LINES = 400;

    @Override
    protected void doGet(HttpServletRequest request, HttpServletResponse response) throws IOException {
        response.setContentType("text/plain;charset=UTF-8");
        response.setHeader("Cache-Control", "no-store");
        PrintWriter out = response.getWriter();

        String source = request.getParameter("source");
        File file = null;
        if ("setup".equals(source)) {
            String projectDir = readProjectDir();
            if (projectDir != null) {
                file = new File(projectDir, "logs/auto-setup.log");
            }
        } else if ("catalina".equals(source)) {
            file = newestTomcatLog("catalina.");
        } else if ("app".equals(source)) {
            file = newestTomcatLog("localhost.");
        }

        if (file == null || !file.exists()) {
            out.println("No log file found yet. (Run start.bat once to create the setup log.)");
            return;
        }

        out.println("# " + file.getName() + "  (last " + MAX_LINES + " lines)");
        for (String line : lastLines(file)) {
            out.println(line);
        }
    }

    /** Reads the file and keeps only the last MAX_LINES lines. */
    private LinkedList<String> lastLines(File file) throws IOException {
        LinkedList<String> lines = new LinkedList<String>();
        try (BufferedReader reader = new BufferedReader(
                new InputStreamReader(new FileInputStream(file), "UTF-8"))) {
            String line;
            while ((line = reader.readLine()) != null) {
                lines.add(line.replace("﻿", ""));   // remove a BOM if there is one
                if (lines.size() > MAX_LINES) {
                    lines.removeFirst();
                }
            }
        }
        return lines;
    }

    /** Newest file in Tomcat's logs folder whose name starts with the prefix and ends with .log */
    private File newestTomcatLog(String prefix) {
        File logDir = new File(System.getProperty("catalina.base"), "logs");
        File[] files = logDir.listFiles();
        if (files == null) {
            return null;
        }
        File newest = null;
        for (int i = 0; i < files.length; i++) {
            File f = files[i];
            if (f.getName().startsWith(prefix) && f.getName().endsWith(".log")) {
                if (newest == null || f.lastModified() > newest.lastModified()) {
                    newest = f;
                }
            }
        }
        return newest;
    }

    /** build.bat writes the project folder into app.properties (project.dir=...). */
    private String readProjectDir() {
        try (InputStream in = getClass().getClassLoader().getResourceAsStream("app.properties")) {
            if (in == null) {
                return null;
            }
            Properties props = new Properties();
            props.load(in);
            return props.getProperty("project.dir");
        } catch (IOException e) {
            return null;
        }
    }
}
