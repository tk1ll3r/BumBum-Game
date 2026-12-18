package defpackage;

/* JADX INFO: loaded from: classes.dex */
public final class pk {
    public String a;
    private int b;

    public pk(int i, String str) {
        this.b = i;
        if (str == null || str.trim().length() == 0) {
            this.a = oy.a(i);
        } else {
            this.a = String.valueOf(str) + " (response: " + oy.a(i) + ")";
        }
    }

    public final boolean a() {
        return this.b == 0;
    }

    public final boolean b() {
        return !a();
    }

    public final String toString() {
        return "IabResult: " + this.a;
    }
}