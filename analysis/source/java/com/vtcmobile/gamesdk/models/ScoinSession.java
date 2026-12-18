package com.vtcmobile.gamesdk.models;

import android.os.Parcel;
import android.os.Parcelable;
import android.text.TextUtils;
import com.facebook.AccessToken;
import com.facebook.share.internal.ShareConstants;
import defpackage.of;
import defpackage.pp;
import org.json.JSONException;
import org.json.JSONObject;

/* JADX INFO: loaded from: classes.dex */
public class ScoinSession implements Parcelable {
    public static final Parcelable.Creator CREATOR = new of();
    public String accessToken;
    public int accountType;
    public String email;
    public String expireDate;
    public String refreshToken;
    public String userId;
    public String userName;

    public ScoinSession(Parcel parcel) {
        this.accessToken = parcel.readString();
        this.refreshToken = parcel.readString();
        this.expireDate = parcel.readString();
        this.userId = parcel.readString();
        this.userName = parcel.readString();
        this.email = parcel.readString();
        this.accountType = parcel.readInt();
    }

    public ScoinSession() {
    }

    @Override // android.os.Parcelable
    public int describeContents() {
        return 0;
    }

    @Override // android.os.Parcelable
    public void writeToParcel(Parcel parcel, int i) {
        parcel.writeString(this.accessToken);
        parcel.writeString(this.refreshToken);
        parcel.writeString(this.expireDate);
        parcel.writeString(this.userId);
        parcel.writeString(this.userName);
        parcel.writeString(this.email);
        parcel.writeInt(this.accountType);
    }

    public static ScoinSession a(JSONObject jSONObject) {
        ScoinSession scoinSession;
        JSONException e;
        String string;
        try {
            if (jSONObject.has(ShareConstants.WEB_DIALOG_PARAM_DATA)) {
                jSONObject = jSONObject.getJSONObject(ShareConstants.WEB_DIALOG_PARAM_DATA);
            }
            scoinSession = new ScoinSession();
            try {
                String string2 = jSONObject.getString("access_token");
                if (!jSONObject.has("refresh_token")) {
                    string = "";
                } else {
                    string = jSONObject.getString("refresh_token");
                }
                String string3 = jSONObject.getString(AccessToken.EXPIRES_IN_KEY);
                String string4 = "";
                if (jSONObject.has("username")) {
                    string4 = jSONObject.getString("username");
                }
                if (jSONObject.has("username")) {
                    if (jSONObject.getString("username").startsWith("_fastlogin_")) {
                        scoinSession.accountType = 1;
                    } else {
                        scoinSession.accountType = 0;
                    }
                }
                String string5 = jSONObject.getString(AccessToken.USER_ID_KEY);
                if ("null".equals(string5)) {
                    return null;
                }
                if (jSONObject.has("email")) {
                    scoinSession.email = jSONObject.getString("email");
                }
                scoinSession.accessToken = string2;
                scoinSession.refreshToken = string;
                scoinSession.expireDate = string3;
                scoinSession.userId = string5;
                scoinSession.userName = string4;
                if (!jSONObject.has("hash") || TextUtils.equals(jSONObject.getString("hash"), pp.a(String.valueOf(string2) + string3 + string + string5 + string4))) {
                    return scoinSession;
                }
                return null;
            } catch (JSONException e2) {
                e = e2;
                e.printStackTrace();
                return scoinSession;
            }
        } catch (JSONException e3) {
            scoinSession = null;
            e = e3;
        }
    }
}