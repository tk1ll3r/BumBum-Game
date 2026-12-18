package defpackage;

import android.view.View;
import com.vtcmobile.gamesdk.widgets.FloatButton;

/* JADX INFO: loaded from: classes.dex */
public final class qt implements View.OnClickListener {
    private /* synthetic */ FloatButton a;

    public qt(FloatButton floatButton) {
        this.a = floatButton;
    }

    @Override // android.view.View.OnClickListener
    public final void onClick(View view) {
        if (FloatButton.f(this.a) != null) {
            FloatButton.f(this.a).onClick(FloatButton.g(this.a));
        }
    }
}