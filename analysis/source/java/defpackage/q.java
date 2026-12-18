package defpackage;

import android.content.Context;
import android.graphics.Bitmap;
import android.support.v7.widget.RecyclerView;
import android.view.LayoutInflater;
import android.view.ViewGroup;
import com.vtcmobile.gamesdk.R;
import java.util.List;

/* JADX INFO: loaded from: classes.dex */
public final class q extends RecyclerView.Adapter {
    List a;
    private LayoutInflater b;
    private Context c;
    private s d;

    @Override // android.support.v7.widget.RecyclerView.Adapter
    public final /* synthetic */ void onBindViewHolder(RecyclerView.ViewHolder viewHolder, int i) {
        ((r) viewHolder).a.setImageBitmap((Bitmap) this.a.get(i));
    }

    public q(List list, Context context, s sVar) {
        this.a = list;
        this.c = context;
        this.d = sVar;
        this.b = LayoutInflater.from(this.c);
    }

    @Override // android.support.v7.widget.RecyclerView.Adapter
    public final int getItemCount() {
        if (this.a != null) {
            return this.a.size();
        }
        return 0;
    }

    @Override // android.support.v7.widget.RecyclerView.Adapter
    public final /* synthetic */ RecyclerView.ViewHolder onCreateViewHolder(ViewGroup viewGroup, int i) {
        return new r(this, this.b.inflate(R.layout.selected_photo_item, (ViewGroup) null));
    }
}