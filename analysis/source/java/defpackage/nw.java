package defpackage;

import android.os.Parcel;
import android.os.Parcelable;

/* JADX INFO: loaded from: classes.dex */
public final class nw implements Parcelable {
    public static final Parcelable.Creator CREATOR = new nx();
    public String a;
    public String b;

    protected nw(Parcel parcel) {
        this.a = parcel.readString();
        this.b = parcel.readString();
    }

    public nw() {
    }

    @Override // android.os.Parcelable
    public final int describeContents() {
        return 0;
    }

    @Override // android.os.Parcelable
    public final void writeToParcel(Parcel parcel, int i) {
        parcel.writeString(this.a);
        parcel.writeString(this.b);
    }
}