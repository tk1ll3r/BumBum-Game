package defpackage;

import android.graphics.drawable.Drawable;
import android.view.View;
import android.widget.TextView;
import com.vtcmobile.gamesdk.R;
import com.vtcmobile.gamesdk.widgets.ScoinTextView;
import com.vtcmobile.gamesdk.widgets.TExpandableTextView;

/* JADX INFO: loaded from: classes.dex */
public final class rh extends rj {
    private final /* synthetic */ boolean a;
    private final /* synthetic */ ScoinTextView b;
    private final /* synthetic */ ScoinTextView c;

    public rh(boolean z, ScoinTextView scoinTextView, ScoinTextView scoinTextView2) {
        this.a = z;
        this.b = scoinTextView;
        this.c = scoinTextView2;
    }

    @Override // defpackage.rj, android.text.style.ClickableSpan
    public final void onClick(View view) {
        if (this.a) {
            this.b.setLayoutParams(this.b.getLayoutParams());
            this.b.setMaxLines(Integer.MAX_VALUE);
            this.b.setText(this.b.getTag().toString(), TextView.BufferType.SPANNABLE);
            this.b.invalidate();
            Drawable[] compoundDrawables = this.b.getCompoundDrawables();
            this.b.setCompoundDrawablesWithIntrinsicBounds(compoundDrawables[0], compoundDrawables[1], TExpandableTextView.a().getResources().getDrawable(R.drawable.ic_arrow_close_blue), compoundDrawables[3]);
            this.b.setActionIconId(R.drawable.ic_arrow_open_blue);
            this.b.setListener(new ri(this, this.b, this.c));
            this.c.setVisibility(0);
        }
    }
}