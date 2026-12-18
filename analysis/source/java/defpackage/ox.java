package defpackage;

/* JADX INFO: loaded from: classes.dex */
public final class ox extends Exception {
    pk a;

    private ox(pk pkVar) {
        this(pkVar, (Exception) null);
    }

    public ox(int i, String str) {
        this(new pk(i, str));
    }

    public ox(int i, String str, Exception exc) {
        this(new pk(i, str), exc);
    }

    private ox(pk pkVar, Exception exc) {
        super(pkVar.a, exc);
        this.a = pkVar;
    }
}