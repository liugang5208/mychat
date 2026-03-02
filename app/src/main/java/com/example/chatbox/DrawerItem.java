package com.example.chatbox;

public class DrawerItem {
    private String title;
    private int iconRes; // Placeholder
    private boolean isStarred;

    public DrawerItem(String title, boolean isStarred) {
        this.title = title;
        this.isStarred = isStarred;
    }

    public String getTitle() { return title; }
    public boolean isStarred() { return isStarred; }
}
