package defpackage;

import android.os.CountDownTimer;

/* JADX INFO: loaded from: classes.dex */
final class ey extends CountDownTimer {
    private /* synthetic */ ex a;

    /* JADX WARN: 'super' call moved to the top of the method (can break code semantics) */
    ey(ex exVar, long j, long j2) {
        super(120000L, 1000L);
        this.a = exVar;
    }

    @Override // android.os.CountDownTimer
    public final void onTick(long j) {
        this.a.l.setText("Chưa có cuộc gọi nhỡ, thử lại sau " + (j / 1000) + " s");
    }

    @Override // android.os.CountDownTimer
    public final void onFinish() {
        this.a.l.setText("Nhận lại cuộc gọi nhỡ");
        this.a.l.setEnabled(true);
    }
}