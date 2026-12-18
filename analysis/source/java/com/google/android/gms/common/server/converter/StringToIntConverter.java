package com.google.android.gms.common.server.converter;

import android.os.Parcel;
import com.google.android.gms.common.internal.safeparcel.SafeParcelable;
import com.google.android.gms.common.server.response.FastJsonResponse;
import java.util.ArrayList;
import java.util.HashMap;

/* JADX INFO: loaded from: classes.dex */
public final class StringToIntConverter implements SafeParcelable, FastJsonResponse.zza<String, Integer> {
    public static final zzb CREATOR = new zzb();
    private final HashMap<String, Integer> zzUt;
    private final HashMap<Integer, String> zzUu;
    private final ArrayList<Entry> zzUv;
    private final int zzzH;

    public static final class Entry implements SafeParcelable {
        public static final zzc CREATOR = new zzc();
        final int versionCode;
        final String zzUw;
        final int zzUx;

        Entry(int versionCode, String stringValue, int intValue) {
            this.versionCode = versionCode;
            this.zzUw = stringValue;
            this.zzUx = intValue;
        }

        Entry(String stringValue, int intValue) {
            this.versionCode = 1;
            this.zzUw = stringValue;
            this.zzUx = intValue;
        }

        @Override // android.os.Parcelable
        public int describeContents() {
            zzc zzcVar = CREATOR;
            return 0;
        }

        @Override // android.os.Parcelable
        public void writeToParcel(Parcel out, int flags) {
            zzc zzcVar = CREATOR;
            zzc.zza(this, out, flags);
        }
    }

    public StringToIntConverter() {
        this.zzzH = 1;
        this.zzUt = new HashMap<>();
        this.zzUu = new HashMap<>();
        this.zzUv = null;
    }

    StringToIntConverter(int versionCode, ArrayList<Entry> serializedMap) {
        this.zzzH = versionCode;
        this.zzUt = new HashMap<>();
        this.zzUu = new HashMap<>();
        this.zzUv = null;
        zzb(serializedMap);
    }

    private void zzb(ArrayList<Entry> arrayList) {
        for (Entry entry : arrayList) {
            zzg(entry.zzUw, entry.zzUx);
        }
    }

    @Override // android.os.Parcelable
    public int describeContents() {
        zzb zzbVar = CREATOR;
        return 0;
    }

    int getVersionCode() {
        return this.zzzH;
    }

    @Override // android.os.Parcelable
    public void writeToParcel(Parcel out, int flags) {
        zzb zzbVar = CREATOR;
        zzb.zza(this, out, flags);
    }

    @Override // com.google.android.gms.common.server.response.FastJsonResponse.zza
    /* JADX INFO: renamed from: zzb, reason: merged with bridge method [inline-methods] */
    public String convertBack(Integer num) {
        String str = this.zzUu.get(num);
        return (str == null && this.zzUt.containsKey("gms_unknown")) ? "gms_unknown" : str;
    }

    public StringToIntConverter zzg(String str, int i) {
        this.zzUt.put(str, Integer.valueOf(i));
        this.zzUu.put(Integer.valueOf(i), str);
        return this;
    }

    ArrayList<Entry> zzmv() {
        ArrayList<Entry> arrayList = new ArrayList<>();
        for (String str : this.zzUt.keySet()) {
            arrayList.add(new Entry(str, this.zzUt.get(str).intValue()));
        }
        return arrayList;
    }

    @Override // com.google.android.gms.common.server.response.FastJsonResponse.zza
    public int zzmw() {
        return 7;
    }

    @Override // com.google.android.gms.common.server.response.FastJsonResponse.zza
    public int zzmx() {
        return 0;
    }
}