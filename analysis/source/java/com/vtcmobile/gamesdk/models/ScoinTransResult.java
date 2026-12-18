package com.vtcmobile.gamesdk.models;

import android.os.Parcel;
import android.os.Parcelable;
import com.facebook.internal.NativeProtocol;
import com.facebook.share.internal.ShareConstants;
import defpackage.oi;
import org.json.JSONException;
import org.json.JSONObject;

/* JADX INFO: loaded from: classes.dex */
public class ScoinTransResult implements Parcelable {
    public static final Parcelable.Creator CREATOR = new oi();
    public int amount;
    public String currency;
    public int errorCode;
    public int inGameAmount;
    public String message;
    public String partnerInfo;
    public String paymentType;
    public boolean status;
    public String time;
    public long transId;

    public ScoinTransResult(Parcel parcel) {
        this.status = parcel.readByte() != 0;
        this.errorCode = parcel.readInt();
        this.message = parcel.readString();
        this.amount = parcel.readInt();
        this.time = parcel.readString();
        this.transId = parcel.readLong();
        this.currency = parcel.readString();
        this.paymentType = parcel.readString();
        this.inGameAmount = parcel.readInt();
        this.partnerInfo = parcel.readString();
    }

    public ScoinTransResult() {
    }

    @Override // android.os.Parcelable
    public int describeContents() {
        return 0;
    }

    @Override // android.os.Parcelable
    public void writeToParcel(Parcel parcel, int i) {
        parcel.writeByte((byte) (this.status ? 1 : 0));
        parcel.writeInt(this.errorCode);
        parcel.writeString(this.message);
        parcel.writeInt(this.amount);
        parcel.writeString(this.time);
        parcel.writeLong(this.transId);
        parcel.writeString(this.currency);
        parcel.writeString(this.paymentType);
        parcel.writeInt(this.inGameAmount);
        parcel.writeString(this.partnerInfo);
    }

    public static ScoinTransResult deserialize(JSONObject jSONObject) {
        try {
            ScoinTransResult scoinTransResult = new ScoinTransResult();
            scoinTransResult.status = jSONObject.getBoolean("status");
            scoinTransResult.errorCode = jSONObject.getInt(NativeProtocol.BRIDGE_ARG_ERROR_CODE);
            scoinTransResult.message = jSONObject.getString("message");
            if (jSONObject.has(ShareConstants.WEB_DIALOG_PARAM_DATA)) {
                JSONObject jSONObject2 = jSONObject.getJSONObject(ShareConstants.WEB_DIALOG_PARAM_DATA);
                scoinTransResult.amount = jSONObject2.getInt("amount");
                scoinTransResult.time = jSONObject2.getString("time");
                scoinTransResult.paymentType = jSONObject2.getString(ShareConstants.MEDIA_TYPE);
                scoinTransResult.transId = jSONObject2.getLong("transaction_id");
                scoinTransResult.currency = jSONObject2.getString("currency");
                return scoinTransResult;
            }
            return scoinTransResult;
        } catch (JSONException e) {
            e.printStackTrace();
            return null;
        }
    }
}