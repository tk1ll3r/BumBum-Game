package defpackage;

import android.os.CountDownTimer;

/* JADX INFO: loaded from: classes.dex */
final class ky extends CountDownTimer {
    private /* synthetic */ kx a;

    /* JADX WARN: 'super' call moved to the top of the method (can break code semantics) */
    ky(kx kxVar, long j, long j2) {
        super(120000L, 1000L);
        this.a = kxVar;
    }

    @Override // android.os.CountDownTimer
    public final void onTick(long j) {
        this.a.o.setText("Chưa có cuộc gọi nhỡ, thử lại sau " + (j / 1000) + " s");
    }

    @Override // android.os.CountDownTimer
    public final void onFinish() {
        this.a.o.setText("Nhận lại cuộc gọi nhỡ");
        this.a.o.setEnabled(true);
    }
}