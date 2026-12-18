package defpackage;

import android.os.Parcel;
import android.os.Parcelable;
import java.util.ArrayList;
import java.util.List;
import org.json.JSONArray;
import org.json.JSONException;
import org.json.JSONObject;

/* JADX INFO: loaded from: classes.dex */
public final class no implements Parcelable {
    public static final Parcelable.Creator CREATOR = new np();
    public List a;
    private boolean b;
    private int c;
    private String d;
    private long e;
    private String f;

    protected no(Parcel parcel) {
        this.b = parcel.readByte() != 0;
        this.c = parcel.readInt();
        this.d = parcel.readString();
        this.e = parcel.readLong();
        this.f = parcel.readString();
        if (parcel.readByte() == 1) {
            this.a = new ArrayList();
            parcel.readList(this.a, nq.class.getClassLoader());
        } else {
            this.a = null;
        }
    }

    public no() {
    }

    @Override // android.os.Parcelable
    public final int describeContents() {
        return 0;
    }

    @Override // android.os.Parcelable
    public final void writeToParcel(Parcel parcel, int i) {
        parcel.writeByte((byte) (this.b ? 1 : 0));
        parcel.writeInt(this.c);
        parcel.writeString(this.d);
        parcel.writeLong(this.e);
        parcel.writeString(this.f);
        if (this.a == null) {
            parcel.writeByte((byte) 0);
        } else {
            parcel.writeByte((byte) 1);
            parcel.writeList(this.a);
        }
    }

    public static no a(JSONObject jSONObject) {
        ArrayList arrayList = new ArrayList();
        try {
            JSONObject jSONObject2 = jSONObject.getJSONObject("data");
            JSONArray jSONArray = jSONObject2.getJSONArray("options");
            no noVar = new no();
            for (int i = 0; i < jSONArray.length(); i++) {
                JSONObject jSONObject3 = jSONArray.getJSONObject(i);
                nq nqVar = new nq();
                nqVar.a = jSONObject3.getString("telco");
                JSONArray jSONArray2 = jSONObject3.getJSONArray("option");
                ArrayList arrayList2 = new ArrayList();
                for (int i2 = 0; i2 < jSONArray2.length(); i2++) {
                    nm nmVar = new nm();
                    JSONObject jSONObject4 = jSONArray2.getJSONObject(i2);
                    nmVar.c = jSONObject4.getInt("amount");
                    nmVar.e = jSONObject4.getString("currency");
                    nmVar.b = jSONObject4.getString("short_code");
                    nmVar.a = jSONObject4.getString("syntax");
                    nmVar.d = jSONObject4.getInt("game_currency");
                    nmVar.f = jSONObject2.getLong("transaction_id");
                    arrayList2.add(nmVar);
                }
                nqVar.b = arrayList2;
                arrayList.add(nqVar);
            }
            noVar.a = arrayList;
            noVar.e = jSONObject2.getLong("transaction_id");
            noVar.c = jSONObject.getInt("error_code");
            return noVar;
        } catch (JSONException e) {
            e.printStackTrace();
            return null;
        }
    }
}