package defpackage;

import android.os.CountDownTimer;

/* JADX INFO: loaded from: classes.dex */
final class iu extends CountDownTimer {
    private /* synthetic */ it a;

    /* JADX WARN: 'super' call moved to the top of the method (can break code semantics) */
    iu(it itVar, long j, long j2) {
        super(120000L, 1000L);
        this.a = itVar;
    }

    @Override // android.os.CountDownTimer
    public final void onTick(long j) {
        this.a.j.setText("Chưa có cuộc gọi nhỡ, thử lại sau " + (j / 1000) + " s");
    }

    @Override // android.os.CountDownTimer
    public final void onFinish() {
        this.a.j.setText("Nhận lại cuộc gọi nhỡ");
        this.a.j.setEnabled(true);
    }
}