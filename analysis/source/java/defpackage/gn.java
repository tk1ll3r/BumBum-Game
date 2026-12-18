package defpackage;

import android.content.Intent;
import android.view.View;
import com.vtcmobile.gamesdk.ComposeSupportActivity;

/* JADX INFO: loaded from: classes.dex */
final class gn implements View.OnClickListener {
    private /* synthetic */ gl a;

    gn(gl glVar) {
        this.a = glVar;
    }

    @Override // android.view.View.OnClickListener
    public final void onClick(View view) {
        this.a.startActivity(new Intent(this.a.b, (Class<?>) ComposeSupportActivity.class));
    }
}