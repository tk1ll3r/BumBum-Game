package defpackage;

import android.os.CountDownTimer;
import com.vtcmobile.gamesdk.widgets.FloatButton;

/* JADX INFO: loaded from: classes.dex */
public final class qs extends CountDownTimer {
    private /* synthetic */ FloatButton a;

    /* JADX WARN: 'super' call moved to the top of the method (can break code semantics) */
    public qs(FloatButton floatButton, long j, long j2) {
        super(3000L, 1000L);
        this.a = floatButton;
    }

    @Override // android.os.CountDownTimer
    public final void onTick(long j) {
    }

    @Override // android.os.CountDownTimer
    public final void onFinish() {
        FloatButton.e(this.a);
    }
}