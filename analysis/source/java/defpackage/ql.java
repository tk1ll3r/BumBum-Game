package defpackage;

/* JADX INFO: loaded from: classes.dex */
public final class ql {
    public static final ql a;
    final int b;
    final int c;
    final int d;

    static {
        qm qmVar = new qm();
        qmVar.a = 3000;
        a = new ql(qmVar, (byte) 0);
    }

    private ql(qm qmVar) {
        this.b = qmVar.a;
        this.c = 0;
        this.d = 0;
    }

    /* synthetic */ ql(qm qmVar, byte b) {
        this(qmVar);
    }

    public final String toString() {
        return "Configuration{durationInMilliseconds=" + this.b + ", inAnimationResId=" + this.c + ", outAnimationResId=" + this.d + '}';
    }
}