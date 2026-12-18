package defpackage;

import android.content.Intent;
import android.net.Uri;
import android.view.View;

/* JADX INFO: loaded from: classes.dex */
final class gt implements View.OnClickListener {
    private /* synthetic */ gs a;

    gt(gs gsVar) {
        this.a = gsVar;
    }

    @Override // android.view.View.OnClickListener
    public final void onClick(View view) {
        Intent intent = new Intent("android.intent.action.DIAL");
        intent.setData(Uri.parse("tel:19001104"));
        this.a.startActivity(intent);
    }
}