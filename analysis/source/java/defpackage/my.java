package defpackage;

import android.graphics.Bitmap;
import android.os.Parcel;
import android.os.Parcelable;
import android.text.TextUtils;
import java.util.ArrayList;
import java.util.List;
import org.json.JSONArray;
import org.json.JSONException;
import org.json.JSONObject;

/* JADX INFO: loaded from: classes.dex */
public final class my implements Parcelable {
    public static final Parcelable.Creator CREATOR = new mz();
    public String a;
    public String b;
    public String c;
    public String d;
    public int e;
    public Bitmap f;
    private String g;
    private String h;

    protected my(Parcel parcel) {
        this.g = parcel.readString();
        this.a = parcel.readString();
        this.b = parcel.readString();
        this.h = parcel.readString();
        this.c = parcel.readString();
        this.d = parcel.readString();
        this.e = parcel.readInt();
    }

    public my() {
    }

    @Override // android.os.Parcelable
    public final int describeContents() {
        return 0;
    }

    @Override // android.os.Parcelable
    public final void writeToParcel(Parcel parcel, int i) {
        parcel.writeString(this.g);
        parcel.writeString(this.a);
        parcel.writeString(this.b);
        parcel.writeString(this.h);
        parcel.writeString(this.c);
        parcel.writeString(this.d);
        parcel.writeInt(this.e);
    }

    public static List a(JSONObject jSONObject) {
        ArrayList arrayList = new ArrayList();
        try {
            JSONArray jSONArray = jSONObject.getJSONArray("Data");
            for (int i = 0; i < jSONArray.length(); i++) {
                JSONObject jSONObject2 = jSONArray.getJSONObject(i);
                my myVar = new my();
                myVar.g = jSONObject2.getString("Id");
                myVar.a = jSONObject2.getString("PathFile");
                myVar.b = jSONObject2.getString("Title");
                myVar.c = jSONObject2.getString("Message");
                myVar.d = pp.d(jSONObject2.getString("DateTimeFormat"));
                if (TextUtils.equals(jSONObject2.getString("UserActive"), "Unknow")) {
                    myVar.e = 1;
                } else {
                    myVar.e = 0;
                }
                arrayList.add(myVar);
            }
            return arrayList;
        } catch (JSONException e) {
            e.printStackTrace();
            return null;
        }
    }
}