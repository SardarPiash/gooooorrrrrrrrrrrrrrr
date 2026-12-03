package com.library.model;

/**
 * One row of the "categories" table.
 * bookCount is filled by CategoryDAO so the page can show how many books use it.
 */
public class Category {

    private int id;
    private String name;
    private int bookCount;

    public int getId() { return id; }
    public void setId(int id) { this.id = id; }

    public String getName() { return name; }
    public void setName(String name) { this.name = name; }

    public int getBookCount() { return bookCount; }
    public void setBookCount(int bookCount) { this.bookCount = bookCount; }
}
