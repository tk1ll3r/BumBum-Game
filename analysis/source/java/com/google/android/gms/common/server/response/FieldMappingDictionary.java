package com.google.android.gms.common.server.response;

import android.os.Parcel;
import com.google.android.gms.common.internal.safeparcel.SafeParcelable;
import com.google.android.gms.common.internal.zzv;
import java.util.ArrayList;
import java.util.HashMap;
import java.util.Iterator;
import java.util.Map;

/* JADX INFO: loaded from: classes.dex */
public class FieldMappingDictionary implements SafeParcelable {
    public static final zzc CREATOR = new zzc();
    private final HashMap<String, Map<String, FastJsonResponse.Field<?, ?>>> zzUI;
    private final ArrayList<Entry> zzUJ;
    private final String zzUK;
    private final int zzzH;

    public static class Entry implements SafeParcelable {
        public static final zzd CREATOR = new zzd();
        final String className;
        final int versionCode;
        final ArrayList<FieldMapPair> zzUL;

        Entry(int versionCode, String className, ArrayList<FieldMapPair> fieldMapping) {
            this.versionCode = versionCode;
            this.className = className;
            this.zzUL = fieldMapping;
        }

        Entry(String className, Map<String, FastJsonResponse.Field<?, ?>> fieldMap) {
            this.versionCode = 1;
            this.className = className;
            this.zzUL = zzA(fieldMap);
        }

        private static ArrayList<FieldMapPair> zzA(Map<String, FastJsonResponse.Field<?, ?>> map) {
            if (map == null) {
                return null;
            }
            ArrayList<FieldMapPair> arrayList = new ArrayList<>();
            for (String str : map.keySet()) {
                arrayList.add(new FieldMapPair(str, map.get(str)));
            }
            return arrayList;
        }

        @Override // android.os.Parcelable
        public int describeContents() {
            zzd zzdVar = CREATOR;
            return 0;
        }

        @Override // android.os.Parcelable
        public void writeToParcel(Parcel out, int flags) {
            zzd zzdVar = CREATOR;
            zzd.zza(this, out, flags);
        }

        HashMap<String, FastJsonResponse.Field<?, ?>> zzmP() {
            HashMap<String, FastJsonResponse.Field<?, ?>> map = new HashMap<>();
            int size = this.zzUL.size();
            for (int i = 0; i < size; i++) {
                FieldMapPair fieldMapPair = this.zzUL.get(i);
                map.put(fieldMapPair.zzgk, fieldMapPair.zzUM);
            }
            return map;
        }
    }

    public static class FieldMapPair implements SafeParcelable {
        public static final zzb CREATOR = new zzb();
        final int versionCode;
        final FastJsonResponse.Field<?, ?> zzUM;
        final String zzgk;

        FieldMapPair(int versionCode, String key, FastJsonResponse.Field<?, ?> value) {
            this.versionCode = versionCode;
            this.zzgk = key;
            this.zzUM = value;
        }

        FieldMapPair(String key, FastJsonResponse.Field<?, ?> value) {
            this.versionCode = 1;
            this.zzgk = key;
            this.zzUM = value;
        }

        @Override // android.os.Parcelable
        public int describeContents() {
            zzb zzbVar = CREATOR;
            return 0;
        }

        @Override // android.os.Parcelable
        public void writeToParcel(Parcel out, int flags) {
            zzb zzbVar = CREATOR;
            zzb.zza(this, out, flags);
        }
    }

    FieldMappingDictionary(int versionCode, ArrayList<Entry> serializedDictionary, String rootClassName) {
        this.zzzH = versionCode;
        this.zzUJ = null;
        this.zzUI = zzc(serializedDictionary);
        this.zzUK = (String) zzv.zzr(rootClassName);
        zzmL();
    }

    public FieldMappingDictionary(Class<? extends FastJsonResponse> rootClazz) {
        this.zzzH = 1;
        this.zzUJ = null;
        this.zzUI = new HashMap<>();
        this.zzUK = rootClazz.getCanonicalName();
    }

    private static HashMap<String, Map<String, FastJsonResponse.Field<?, ?>>> zzc(ArrayList<Entry> arrayList) {
        HashMap<String, Map<String, FastJsonResponse.Field<?, ?>>> map = new HashMap<>();
        int size = arrayList.size();
        for (int i = 0; i < size; i++) {
            Entry entry = arrayList.get(i);
            map.put(entry.className, entry.zzmP());
        }
        return map;
    }

    @Override // android.os.Parcelable
    public int describeContents() {
        zzc zzcVar = CREATOR;
        return 0;
    }

    int getVersionCode() {
        return this.zzzH;
    }

    public String toString() {
        StringBuilder sb = new StringBuilder();
        for (String str : this.zzUI.keySet()) {
            sb.append(str).append(":\n");
            Map<String, FastJsonResponse.Field<?, ?>> map = this.zzUI.get(str);
            for (String str2 : map.keySet()) {
                sb.append("  ").append(str2).append(": ");
                sb.append(map.get(str2));
            }
        }
        return sb.toString();
    }

    @Override // android.os.Parcelable
    public void writeToParcel(Parcel out, int flags) {
        zzc zzcVar = CREATOR;
        zzc.zza(this, out, flags);
    }

    public void zza(Class<? extends FastJsonResponse> cls, Map<String, FastJsonResponse.Field<?, ?>> map) {
        this.zzUI.put(cls.getCanonicalName(), map);
    }

    public boolean zzb(Class<? extends FastJsonResponse> cls) {
        return this.zzUI.containsKey(cls.getCanonicalName());
    }

    public Map<String, FastJsonResponse.Field<?, ?>> zzbX(String str) {
        return this.zzUI.get(str);
    }

    public void zzmL() {
        Iterator<String> it = this.zzUI.keySet().iterator();
        while (it.hasNext()) {
            Map<String, FastJsonResponse.Field<?, ?>> map = this.zzUI.get(it.next());
            Iterator<String> it2 = map.keySet().iterator();
            while (it2.hasNext()) {
                map.get(it2.next()).zza(this);
            }
        }
    }

    public void zzmM() {
        for (String str : this.zzUI.keySet()) {
            Map<String, FastJsonResponse.Field<?, ?>> map = this.zzUI.get(str);
            HashMap map2 = new HashMap();
            for (String str2 : map.keySet()) {
                map2.put(str2, map.get(str2).zzmB());
            }
            this.zzUI.put(str, map2);
        }
    }

    ArrayList<Entry> zzmN() {
        ArrayList<Entry> arrayList = new ArrayList<>();
        for (String str : this.zzUI.keySet()) {
            arrayList.add(new Entry(str, this.zzUI.get(str)));
        }
        return arrayList;
    }

    public String zzmO() {
        return this.zzUK;
    }
}