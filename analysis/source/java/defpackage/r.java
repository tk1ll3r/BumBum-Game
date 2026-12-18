package defpackage;

import android.support.v7.widget.RecyclerView;
import android.view.View;
import android.widget.ImageButton;
import com.vtcmobile.gamesdk.R;
import com.vtcmobile.gamesdk.widgets.PhotoImageView;

/* JADX INFO: loaded from: classes.dex */
public final class r extends RecyclerView.ViewHolder implements View.OnClickListener {
    PhotoImageView a;
    private ImageButton b;
    private /* synthetic */ q c;

    /* JADX WARN: 'super' call moved to the top of the method (can break code semantics) */
    public r(q qVar, View view) {
        super(view);
        this.c = qVar;
        this.a = (PhotoImageView) view.findViewById(R.id.selected_photo);
        this.b = (ImageButton) view.findViewById(R.id.btn_clear_photo);
        this.b.setOnClickListener(this);
    }

    @Override // android.view.View.OnClickListener
    public final void onClick(View view) {
        q qVar = this.c;
        int position = getPosition();
        qVar.a.remove(position);
        qVar.notifyItemRemoved(position);
        if (this.c.d != null) {
            this.c.d.a();
        }
    }
}