package defpackage;

import android.os.Parcel;
import android.os.Parcelable;
import java.util.ArrayList;
import java.util.List;

/* JADX INFO: loaded from: classes.dex */
public class od implements Parcelable {
    public static final Parcelable.Creator CREATOR = new oe();
    public String a;
    public List b;
    private String c;

    protected od(Parcel parcel) {
        this.a = parcel.readString();
        this.c = parcel.readString();
        if (parcel.readByte() == 1) {
            this.b = new ArrayList();
            parcel.readList(this.b, ny.class.getClassLoader());
        } else {
            this.b = null;
        }
    }

    public od() {
    }

    @Override // android.os.Parcelable
    public int describeContents() {
        return 0;
    }

    @Override // android.os.Parcelable
    public void writeToParcel(Parcel parcel, int i) {
        parcel.writeString(this.a);
        parcel.writeString(this.c);
        if (this.b == null) {
            parcel.writeByte((byte) 0);
        } else {
            parcel.writeByte((byte) 1);
            parcel.writeList(this.b);
        }
    }
}