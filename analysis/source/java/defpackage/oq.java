package defpackage;

/* JADX INFO: loaded from: classes.dex */
public enum oq {
    PROFILE(0),
    LOGIN(1);

    /* JADX INFO: renamed from: values, reason: to resolve conflict with enum method */
    public static oq[] valuesCustom() {
        oq[] oqVarArr = new oq[2];
        System.arraycopy(values(), 0, oqVarArr, 0, 2);
        return oqVarArr;
    }

    oq(Integer num) {
    }
}