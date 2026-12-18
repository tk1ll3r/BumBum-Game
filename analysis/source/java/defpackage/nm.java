package defpackage;

import android.os.Parcel;
import android.os.Parcelable;

/* JADX INFO: loaded from: classes.dex */
public class nm implements Parcelable {
    public static final Parcelable.Creator CREATOR = new nn();
    public String a;
    public String b;
    public int c;
    public int d;
    public String e;
    public long f;
    private String g;

    protected nm(Parcel parcel) {
        this.g = parcel.readString();
        this.a = parcel.readString();
        this.b = parcel.readString();
        this.c = parcel.readInt();
        this.d = parcel.readInt();
        this.e = parcel.readString();
        this.f = parcel.readLong();
    }

    public nm() {
    }

    @Override // android.os.Parcelable
    public void writeToParcel(Parcel parcel, int i) {
        parcel.writeString(this.g);
        parcel.writeString(this.a);
        parcel.writeString(this.b);
        parcel.writeInt(this.c);
        parcel.writeInt(this.d);
        parcel.writeString(this.e);
        parcel.writeLong(this.f);
    }

    @Override // android.os.Parcelable
    public int describeContents() {
        return 0;
    }
}