package defpackage;

import com.vtcmobile.gamesdk.widgets.RelativeTimeTextView;

/* JADX INFO: loaded from: classes.dex */
public final class rc implements Runnable {
    private long a;
    private /* synthetic */ RelativeTimeTextView b;

    public rc(RelativeTimeTextView relativeTimeTextView, long j) {
        this.b = relativeTimeTextView;
        this.a = j;
    }

    @Override // java.lang.Runnable
    public final void run() {
        long j = 604800000;
        long jAbs = Math.abs(System.currentTimeMillis() - this.a);
        if (jAbs <= 604800000) {
            if (jAbs > 86400000) {
                j = 86400000;
            } else {
                j = jAbs > 3600000 ? 3600000L : 60000L;
            }
        }
        RelativeTimeTextView.a(this.b);
        RelativeTimeTextView.b(this.b).postDelayed(this, j);
    }
}