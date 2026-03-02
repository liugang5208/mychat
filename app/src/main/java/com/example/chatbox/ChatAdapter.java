package com.example.chatbox;

import android.view.LayoutInflater;
import android.view.View;
import android.view.ViewGroup;
import android.widget.TextView;
import androidx.annotation.NonNull;
import androidx.recyclerview.widget.RecyclerView;
import java.util.List;

public class ChatAdapter extends RecyclerView.Adapter<ChatAdapter.ChatViewHolder> {

    private List<ChatMessage> chatMessages;

    public ChatAdapter(List<ChatMessage> chatMessages) {
        this.chatMessages = chatMessages;
    }

    @NonNull
    @Override
    public ChatViewHolder onCreateViewHolder(@NonNull ViewGroup parent, int viewType) {
        View view = LayoutInflater.from(parent.getContext()).inflate(R.layout.item_chat_message, parent, false);
        return new ChatViewHolder(view);
    }

    @Override
    public void onBindViewHolder(@NonNull ChatViewHolder holder, int position) {
        ChatMessage message = chatMessages.get(position);
        
        // Reset visibility
        holder.userLayout.setVisibility(View.GONE);
        holder.botLayout.setVisibility(View.GONE);
        holder.systemLayout.setVisibility(View.GONE);

        if (message.getContent().equals("You are a helpful assistant.")) {
            holder.systemLayout.setVisibility(View.VISIBLE);
        } else if (message.isBot()) {
            holder.botLayout.setVisibility(View.VISIBLE);
            holder.botText.setText(message.getContent());
        } else {
            holder.userLayout.setVisibility(View.VISIBLE);
            holder.userText.setText(message.getContent());
        }
    }

    @Override
    public int getItemCount() {
        return chatMessages.size();
    }

    static class ChatViewHolder extends RecyclerView.ViewHolder {
        View userLayout, botLayout, systemLayout;
        TextView userText, botText;

        public ChatViewHolder(@NonNull View itemView) {
            super(itemView);
            userLayout = itemView.findViewById(R.id.user_message_layout);
            botLayout = itemView.findViewById(R.id.bot_message_layout);
            systemLayout = itemView.findViewById(R.id.system_message_layout);
            userText = itemView.findViewById(R.id.user_text);
            botText = itemView.findViewById(R.id.bot_text);
        }
    }
}
