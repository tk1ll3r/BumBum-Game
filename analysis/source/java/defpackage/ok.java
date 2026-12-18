package defpackage;

import android.os.Parcel;
import android.os.Parcelable;
import org.json.JSONException;
import org.json.JSONObject;

/* JADX INFO: loaded from: classes.dex */
public final class ok implements Parcelable {
    public static final Parcelable.Creator CREATOR = new ol();
    public String a;
    public String b;
    public String c;
    public String d;
    public String e;
    public String f;
    public Boolean g;
    public Boolean h;
    public Boolean i;
    private String j;

    protected ok(Parcel parcel) {
        Boolean boolValueOf;
        Boolean boolValueOf2;
        Boolean boolValueOf3 = null;
        this.i = false;
        this.j = parcel.readString();
        this.a = parcel.readString();
        this.b = parcel.readString();
        this.c = parcel.readString();
        this.d = parcel.readString();
        this.e = parcel.readString();
        this.f = parcel.readString();
        byte b = parcel.readByte();
        if (b == 2) {
            boolValueOf = null;
        } else {
            boolValueOf = Boolean.valueOf(b != 0);
        }
        this.g = boolValueOf;
        byte b2 = parcel.readByte();
        if (b2 == 2) {
            boolValueOf2 = null;
        } else {
            boolValueOf2 = Boolean.valueOf(b2 != 0);
        }
        this.h = boolValueOf2;
        byte b3 = parcel.readByte();
        if (b3 != 2) {
            boolValueOf3 = Boolean.valueOf(b3 != 0);
        }
        this.i = boolValueOf3;
    }

    public ok() {
        this.i = false;
    }

    @Override // android.os.Parcelable
    public final int describeContents() {
        return 0;
    }

    @Override // android.os.Parcelable
    public final void writeToParcel(Parcel parcel, int i) {
        parcel.writeString(this.j);
        parcel.writeString(this.a);
        parcel.writeString(this.b);
        parcel.writeString(this.c);
        parcel.writeString(this.d);
        parcel.writeString(this.e);
        parcel.writeString(this.f);
        if (this.g == null) {
            parcel.writeByte((byte) 2);
        } else {
            parcel.writeByte((byte) (this.g.booleanValue() ? 1 : 0));
        }
        if (this.h == null) {
            parcel.writeByte((byte) 2);
        } else {
            parcel.writeByte((byte) (this.h.booleanValue() ? 1 : 0));
        }
        if (this.i == null) {
            parcel.writeByte((byte) 2);
        } else {
            parcel.writeByte((byte) (this.i.booleanValue() ? 1 : 0));
        }
    }

    public static ok a(JSONObject jSONObject) {
        ok okVar;
        JSONException e;
        try {
            if (jSONObject.has("data")) {
                jSONObject = jSONObject.getJSONObject("data");
            }
            okVar = new ok();
            try {
                if (jSONObject.has("user_id")) {
                    okVar.j = jSONObject.getString("user_id");
                }
                if (jSONObject.has("username")) {
                    okVar.a = jSONObject.getString("username");
                }
                if (jSONObject.has("email")) {
                    okVar.b = jSONObject.getString("email");
                }
                if (jSONObject.has("mobile")) {
                    okVar.c = jSONObject.getString("mobile");
                }
                if (jSONObject.has("passport")) {
                    okVar.d = jSONObject.getString("passport") != null ? jSONObject.getString("passport") : "";
                }
                if (jSONObject.has("facebook_email")) {
                    okVar.e = jSONObject.getString("facebook_email");
                }
                if (jSONObject.has("google_email")) {
                    okVar.f = jSONObject.getString("google_email");
                }
                if (jSONObject.has("foreign_customer")) {
                    okVar.g = Boolean.valueOf(jSONObject.getBoolean("foreign_customer"));
                }
                if (jSONObject.has("isopenid")) {
                    okVar.h = Boolean.valueOf(jSONObject.getBoolean("isopenid"));
                }
                if (jSONObject.has("lock_account")) {
                    okVar.i = Boolean.valueOf(jSONObject.getBoolean("lock_account"));
                }
            } catch (JSONException e2) {
                e = e2;
                e.printStackTrace();
            }
        } catch (JSONException e3) {
            okVar = null;
            e = e3;
        }
        return okVar;
    }
}