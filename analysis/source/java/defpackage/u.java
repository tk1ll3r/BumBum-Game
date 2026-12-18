package defpackage;

import android.view.View;
import com.vtcmobile.gamesdk.R;

/* JADX INFO: loaded from: classes.dex */
final class u implements View.OnClickListener {
    private /* synthetic */ t a;
    private final /* synthetic */ om b;

    u(t tVar, om omVar) {
        this.a = tVar;
        this.b = omVar;
    }

    @Override // android.view.View.OnClickListener
    public final void onClick(View view) {
        d.a(this.a.c, R.string.confirm_delete_issue, new v(this, this.b));
    }
}