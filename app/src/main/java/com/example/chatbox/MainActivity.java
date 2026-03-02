package com.example.chatbox;

import android.os.Bundle;
import android.view.View;
import androidx.appcompat.app.AppCompatActivity;
import androidx.appcompat.widget.Toolbar;
import androidx.drawerlayout.widget.DrawerLayout;
import androidx.recyclerview.widget.LinearLayoutManager;
import androidx.recyclerview.widget.RecyclerView;
import com.google.android.material.navigation.NavigationView;

public class MainActivity extends AppCompatActivity {

    private DrawerLayout drawerLayout;
    private RecyclerView chatRecyclerView;
    private RecyclerView drawerRecyclerView;

    @Override
    protected void onCreate(Bundle savedInstanceState) {
        super.onCreate(savedInstanceState);
        setContentView(R.layout.activity_main);

        Toolbar toolbar = findViewById(R.id.toolbar);
        setSupportActionBar(toolbar);
        getSupportActionBar().setDisplayShowTitleEnabled(false);

        drawerLayout = findViewById(R.id.drawer_layout);
        toolbar.setNavigationOnClickListener(new View.OnClickListener() {
            @Override
            public void onClick(View v) {
                drawerLayout.open();
            }
        });

        chatRecyclerView = findViewById(R.id.chat_recycler_view);
        chatRecyclerView.setLayoutManager(new LinearLayoutManager(this));
        
        java.util.List<ChatMessage> chatMessages = new java.util.ArrayList<>();
        chatMessages.add(new ChatMessage("You are a helpful assistant.", false));
        chatMessages.add(new ChatMessage("你好", false));
        chatMessages.add(new ChatMessage("你好！有什么我可以帮助你的吗？", true));
        
        ChatAdapter chatAdapter = new ChatAdapter(chatMessages);
        chatRecyclerView.setAdapter(chatAdapter);

        drawerRecyclerView = findViewById(R.id.drawer_recycler_view);
        drawerRecyclerView.setLayoutManager(new LinearLayoutManager(this));
        
        java.util.List<DrawerItem> drawerItems = new java.util.ArrayList<>();
        drawerItems.add(new DrawerItem("Just chat", true));
        drawerItems.add(new DrawerItem("Markdown 101 (Example)", true));
        drawerItems.add(new DrawerItem("Software Developer (Example)", true));
        drawerItems.add(new DrawerItem("问好开端", false));
        drawerItems.add(new DrawerItem("Translator (Example)", false));
        drawerItems.add(new DrawerItem("Social Media Influencer...", false));
        drawerItems.add(new DrawerItem("Travel Guide (Example)", false));
        drawerItems.add(new DrawerItem("ChartWhiz", false));
        drawerItems.add(new DrawerItem("Snake Game (Artifact...", false));
        
        DrawerAdapter drawerAdapter = new DrawerAdapter(drawerItems);
        drawerRecyclerView.setAdapter(drawerAdapter);
    }
}
