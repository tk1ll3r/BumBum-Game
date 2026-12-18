package defpackage;

import android.view.View;
import com.vtcmobile.gamesdk.widgets.TabPageIndicator;

/* JADX INFO: loaded from: classes.dex */
public final class rk implements View.OnClickListener {
    private /* synthetic */ TabPageIndicator a;

    public rk(TabPageIndicator tabPageIndicator) {
        this.a = tabPageIndicator;
    }

    @Override // android.view.View.OnClickListener
    public final void onClick(View view) {
        int currentItem = TabPageIndicator.access$0(this.a).getCurrentItem();
        int i = ((rm) view).a;
        TabPageIndicator.access$0(this.a).setCurrentItem(i);
        if (currentItem == i && TabPageIndicator.access$1(this.a) != null) {
            TabPageIndicator.access$1(this.a);
        }
    }
}