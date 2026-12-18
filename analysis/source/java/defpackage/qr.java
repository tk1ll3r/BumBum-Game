package defpackage;

import android.os.Build;
import android.os.CountDownTimer;
import com.vtcmobile.gamesdk.widgets.FloatButton;

/* JADX INFO: loaded from: classes.dex */
public final class qr extends CountDownTimer {
    private /* synthetic */ FloatButton a;

    /* JADX WARN: 'super' call moved to the top of the method (can break code semantics) */
    public qr(FloatButton floatButton, long j, long j2) {
        super(5000L, 1000L);
        this.a = floatButton;
    }

    @Override // android.os.CountDownTimer
    public final void onTick(long j) {
    }

    @Override // android.os.CountDownTimer
    public final void onFinish() {
        if (Build.VERSION.SDK_INT >= 11) {
            FloatButton.a(this.a).setAlpha(FloatButton.b(this.a) / 2.0f);
        }
        if (FloatButton.c(this.a) != null) {
            FloatButton.c(this.a).setAlpha(0.5f);
        }
        this.a.invalidate();
        FloatButton.d(this.a).start();
    }
}