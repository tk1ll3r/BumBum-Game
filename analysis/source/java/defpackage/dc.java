package defpackage;

import android.os.CountDownTimer;

/* JADX INFO: loaded from: classes.dex */
final class dc extends CountDownTimer {
    private /* synthetic */ db a;

    /* JADX WARN: 'super' call moved to the top of the method (can break code semantics) */
    dc(db dbVar, long j, long j2) {
        super(120000L, 1000L);
        this.a = dbVar;
    }

    @Override // android.os.CountDownTimer
    public final void onTick(long j) {
        this.a.m.setText("Chưa có cuộc gọi nhỡ, thử lại sau " + (j / 1000) + " s");
    }

    @Override // android.os.CountDownTimer
    public final void onFinish() {
        this.a.m.setText("Nhận lại cuộc gọi nhỡ");
        this.a.m.setEnabled(true);
    }
}