package defpackage;

import android.graphics.drawable.Drawable;
import android.view.View;
import android.widget.TextView;
import com.vtcmobile.gamesdk.widgets.ScoinTextView;
import com.vtcmobile.gamesdk.widgets.TExpandableTextView;

/* JADX INFO: loaded from: classes.dex */
final class ri implements qo {
    private final /* synthetic */ ScoinTextView a;
    private final /* synthetic */ ScoinTextView b;

    ri(rh rhVar, ScoinTextView scoinTextView, ScoinTextView scoinTextView2) {
        this.a = scoinTextView;
        this.b = scoinTextView2;
    }

    @Override // defpackage.qo
    public final void a(View view) {
        this.a.setLayoutParams(this.a.getLayoutParams());
        this.a.setText(this.a.getTag().toString(), TextView.BufferType.SPANNABLE);
        this.a.invalidate();
        TExpandableTextView.a(this.a, this.b, 3, "Xem thêm", true);
        this.b.setVisibility(8);
        Drawable[] compoundDrawables = this.a.getCompoundDrawables();
        this.a.setCompoundDrawablesWithIntrinsicBounds(compoundDrawables[0], compoundDrawables[1], (Drawable) null, compoundDrawables[3]);
    }
}