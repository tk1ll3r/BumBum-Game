package defpackage;

import android.view.View;
import com.vtcmobile.gamesdk.widgets.TabPageIndicator;

/* JADX INFO: loaded from: classes.dex */
public final class rl implements Runnable {
    private /* synthetic */ TabPageIndicator a;
    private final /* synthetic */ View b;

    public rl(TabPageIndicator tabPageIndicator, View view) {
        this.a = tabPageIndicator;
        this.b = view;
    }

    @Override // java.lang.Runnable
    public final void run() {
        this.a.smoothScrollTo(this.b.getLeft() - ((this.a.getWidth() - this.b.getWidth()) / 2), 0);
        TabPageIndicator.access$3(this.a, null);
    }
}