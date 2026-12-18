package defpackage;

import android.os.Parcel;
import android.os.Parcelable;
import org.json.JSONException;
import org.json.JSONObject;

/* JADX INFO: loaded from: classes.dex */
public final class nc implements Parcelable {
    public static final Parcelable.Creator CREATOR = new nd();
    public String a;
    public String b;
    public String c;
    public String d;
    private String e;

    public nc() {
    }

    protected nc(Parcel parcel) {
        this.e = parcel.readString();
        this.a = parcel.readString();
        this.b = parcel.readString();
        this.c = parcel.readString();
        this.d = parcel.readString();
    }

    @Override // android.os.Parcelable
    public final int describeContents() {
        return 0;
    }

    @Override // android.os.Parcelable
    public final void writeToParcel(Parcel parcel, int i) {
        parcel.writeString(this.e);
        parcel.writeString(this.a);
        parcel.writeString(this.b);
        parcel.writeString(this.c);
        parcel.writeString(this.d);
    }

    public static nc a(JSONObject jSONObject) {
        try {
            nc ncVar = new nc();
            if (jSONObject.has("picture")) {
                ncVar.e = jSONObject.getString("picture");
            }
            if (jSONObject.has("id")) {
                ncVar.a = jSONObject.getString("id");
            }
            if (jSONObject.has("email")) {
                ncVar.d = jSONObject.getString("email");
            }
            if (jSONObject.has("name")) {
                ncVar.c = jSONObject.getString("name");
            }
            if (jSONObject.has("gender")) {
                ncVar.b = jSONObject.getString("gender");
                return ncVar;
            }
            return ncVar;
        } catch (JSONException e) {
            e.printStackTrace();
            return null;
        }
    }
}