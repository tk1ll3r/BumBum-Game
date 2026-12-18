package defpackage;

import android.os.Parcel;
import android.os.Parcelable;

/* JADX INFO: loaded from: classes.dex */
public final class ng implements Parcelable {
    public static final Parcelable.Creator CREATOR = new nh();
    public String a;
    public String b;

    protected ng(Parcel parcel) {
        this.a = parcel.readString();
        this.b = parcel.readString();
    }

    public ng() {
    }

    public ng(String str, String str2) {
        this.a = str;
        this.b = str2;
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