package defpackage;

import java.util.concurrent.Callable;

/* JADX INFO: loaded from: classes.dex */
final class ad implements Callable {
    private /* synthetic */ ac a;

    ad(ac acVar) {
        this.a = acVar;
    }

    /* JADX INFO: Access modifiers changed from: private */
    @Override // java.util.concurrent.Callable
    /* JADX INFO: renamed from: a, reason: merged with bridge method [inline-methods] */
    public Void call() {
        synchronized (this.a) {
            if (this.a.j != null) {
                this.a.h();
                if (this.a.f()) {
                    this.a.e();
                    this.a.l = 0;
                }
            }
        }
        return null;
    }
}