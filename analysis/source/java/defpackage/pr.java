package defpackage;

import android.content.Context;

/* JADX INFO: loaded from: classes.dex */
public abstract class pr {
    String a;
    private Context b;
    private int c;

    public abstract boolean a(String str);

    public pr(Context context, int i) {
        this.b = context;
        this.c = i;
        this.a = this.b.getString(this.c);
    }
}