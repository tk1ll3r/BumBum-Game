package defpackage;

/* JADX INFO: loaded from: classes.dex */
public enum nj {
    FACEBOOK(0),
    GOOGLE(1);

    /* JADX INFO: renamed from: values, reason: to resolve conflict with enum method */
    public static nj[] valuesCustom() {
        nj[] njVarArr = new nj[2];
        System.arraycopy(values(), 0, njVarArr, 0, 2);
        return njVarArr;
    }

    nj(Integer num) {
    }
}