package defpackage;

import android.annotation.TargetApi;
import android.app.Activity;
import android.os.Build;
import android.view.View;
import android.view.ViewTreeObserver;

/* JADX INFO: loaded from: classes.dex */
final class qy implements ViewTreeObserver.OnGlobalLayoutListener {
    private /* synthetic */ qx a;
    private final /* synthetic */ View b;
    private final /* synthetic */ qn c;

    qy(qx qxVar, View view, qn qnVar) {
        this.a = qxVar;
        this.b = view;
        this.c = qnVar;
    }

    @Override // android.view.ViewTreeObserver.OnGlobalLayoutListener
    @TargetApi(16)
    public final void onGlobalLayout() {
        if (Build.VERSION.SDK_INT < 16) {
            this.b.getViewTreeObserver().removeGlobalOnLayoutListener(this);
        } else {
            this.b.getViewTreeObserver().removeOnGlobalLayoutListener(this);
        }
        this.b.startAnimation(this.c.a());
        Activity activity = this.c.a;
        qn qnVar = this.c;
        qx.a(activity, null);
        if (-1 != this.c.d().b) {
            this.a.a(this.c, -1040155167, ((long) this.c.d().b) + this.c.a().getDuration());
        }
    }
}