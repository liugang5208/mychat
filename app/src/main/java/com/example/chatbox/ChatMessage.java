package com.example.chatbox;

public class ChatMessage {
    private String content;
    private boolean isBot;
    private String avatar; // Placeholder for now

    public ChatMessage(String content, boolean isBot) {
        this.content = content;
        this.isBot = isBot;
    }

    public String getContent() { return content; }
    public boolean isBot() { return isBot; }
}
