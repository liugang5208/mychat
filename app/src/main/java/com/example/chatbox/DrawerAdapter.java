package com.example.chatbox;

import android.view.LayoutInflater;
import android.view.View;
import android.view.ViewGroup;
import android.widget.TextView;
import androidx.annotation.NonNull;
import androidx.recyclerview.widget.RecyclerView;
import java.util.List;

public class DrawerAdapter extends RecyclerView.Adapter<DrawerAdapter.DrawerViewHolder> {

    private List<DrawerItem> drawerItems;

    public DrawerAdapter(List<DrawerItem> drawerItems) {
        this.drawerItems = drawerItems;
    }

    @NonNull
    @Override
    public DrawerViewHolder onCreateViewHolder(@NonNull ViewGroup parent, int viewType) {
        View view = LayoutInflater.from(parent.getContext()).inflate(R.layout.item_drawer, parent, false);
        return new DrawerViewHolder(view);
    }

    @Override
    public void onBindViewHolder(@NonNull DrawerViewHolder holder, int position) {
        DrawerItem item = drawerItems.get(position);
        holder.titleText.setText(item.getTitle());
        // For 1:1 look, some use stars and some use dots
        if (item.isStarred()) {
            // Placeholder star color
        } else {
            // Placeholder dots color
        }
    }

    @Override
    public int getItemCount() {
        return drawerItems.size();
    }

    static class DrawerViewHolder extends RecyclerView.ViewHolder {
        TextView titleText;

        public DrawerViewHolder(@NonNull View itemView) {
            super(itemView);
            titleText = itemView.findViewById(R.id.drawer_item_title);
        }
    }
}
