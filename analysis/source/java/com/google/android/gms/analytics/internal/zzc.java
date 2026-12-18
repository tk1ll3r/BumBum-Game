package com.google.android.gms.analytics.internal;

import android.content.Context;
import android.text.TextUtils;
import android.util.Log;
import com.facebook.internal.ServerProtocol;
import com.google.android.gms.analytics.GoogleAnalytics;
import com.google.android.gms.internal.zzht;
import com.google.android.gms.internal.zzkk;

/* JADX INFO: loaded from: classes.dex */
public class zzc {
    private final zze zzFD;

    protected zzc(zze zzeVar) {
        com.google.android.gms.common.internal.zzv.zzr(zzeVar);
        this.zzFD = zzeVar;
    }

    private void zza(int i, String str, Object obj, Object obj2, Object obj3) {
        zzae zzaeVarZzgU = this.zzFD != null ? this.zzFD.zzgU() : null;
        if (zzaeVarZzgU != null) {
            zzaeVarZzgU.zza(i, str, obj, obj2, obj3);
            return;
        }
        String str2 = zzx.zzHf.get();
        if (Log.isLoggable(str2, i)) {
            Log.println(i, str2, zzc(str, obj, obj2, obj3));
        }
    }

    protected static String zzc(String str, Object obj, Object obj2, Object obj3) {
        if (str == null) {
            str = "";
        }
        String strZzf = zzf(obj);
        String strZzf2 = zzf(obj2);
        String strZzf3 = zzf(obj3);
        StringBuilder sb = new StringBuilder();
        String str2 = "";
        if (!TextUtils.isEmpty(str)) {
            sb.append(str);
            str2 = ": ";
        }
        if (!TextUtils.isEmpty(strZzf)) {
            sb.append(str2);
            sb.append(strZzf);
            str2 = ", ";
        }
        if (!TextUtils.isEmpty(strZzf2)) {
            sb.append(str2);
            sb.append(strZzf2);
            str2 = ", ";
        }
        if (!TextUtils.isEmpty(strZzf3)) {
            sb.append(str2);
            sb.append(strZzf3);
        }
        return sb.toString();
    }

    private static String zzf(Object obj) {
        if (obj == null) {
            return "";
        }
        if (obj instanceof String) {
            return (String) obj;
        }
        if (obj instanceof Boolean) {
            return obj == Boolean.TRUE ? ServerProtocol.DIALOG_RETURN_SCOPES_TRUE : "false";
        }
        return obj instanceof Throwable ? ((Throwable) obj).toString() : obj.toString();
    }

    protected Context getContext() {
        return this.zzFD.getContext();
    }

    public void zza(String str, Object obj) {
        zza(2, str, obj, null, null);
    }

    public void zza(String str, Object obj, Object obj2) {
        zza(2, str, obj, obj2, null);
    }

    public void zza(String str, Object obj, Object obj2, Object obj3) {
        zza(3, str, obj, obj2, obj3);
    }

    public void zzaF(String str) {
        zza(2, str, null, null, null);
    }

    public void zzaG(String str) {
        zza(3, str, null, null, null);
    }

    public void zzaH(String str) {
        zza(4, str, null, null, null);
    }

    public void zzaI(String str) {
        zza(5, str, null, null, null);
    }

    public void zzaJ(String str) {
        zza(6, str, null, null, null);
    }

    public void zzb(String str, Object obj) {
        zza(3, str, obj, null, null);
    }

    public void zzb(String str, Object obj, Object obj2) {
        zza(3, str, obj, obj2, null);
    }

    public void zzb(String str, Object obj, Object obj2, Object obj3) {
        zza(5, str, obj, obj2, obj3);
    }

    public void zzc(String str, Object obj) {
        zza(4, str, obj, null, null);
    }

    public void zzc(String str, Object obj, Object obj2) {
        zza(5, str, obj, obj2, null);
    }

    public void zzd(String str, Object obj) {
        zza(5, str, obj, null, null);
    }

    public void zzd(String str, Object obj, Object obj2) {
        zza(6, str, obj, obj2, null);
    }

    public void zze(String str, Object obj) {
        zza(6, str, obj, null, null);
    }

    public GoogleAnalytics zzfT() {
        return this.zzFD.zzgV();
    }

    /* JADX INFO: Access modifiers changed from: protected */
    public zzb zzfZ() {
        return this.zzFD.zzfZ();
    }

    public zze zzgD() {
        return this.zzFD;
    }

    protected void zzgE() {
        if (zzgI().zzhP()) {
            throw new IllegalStateException("Call only supported on the client side");
        }
    }

    protected void zzgF() {
        this.zzFD.zzgF();
    }

    protected zzht zzgG() {
        return this.zzFD.zzgG();
    }

    /* JADX INFO: Access modifiers changed from: protected */
    public zzae zzgH() {
        return this.zzFD.zzgH();
    }

    protected zzq zzgI() {
        return this.zzFD.zzgI();
    }

    protected zzkk zzgJ() {
        return this.zzFD.zzgJ();
    }

    protected zzu zzgK() {
        return this.zzFD.zzgK();
    }

    protected zzah zzgL() {
        return this.zzFD.zzgL();
    }

    protected zzm zzgM() {
        return this.zzFD.zzgY();
    }

    /* JADX INFO: Access modifiers changed from: protected */
    public zza zzgN() {
        return this.zzFD.zzgX();
    }

    /* JADX INFO: Access modifiers changed from: protected */
    public zzj zzgO() {
        return this.zzFD.zzgO();
    }

    /* JADX INFO: Access modifiers changed from: protected */
    public zzt zzgP() {
        return this.zzFD.zzgP();
    }

    public boolean zzgQ() {
        return Log.isLoggable(zzx.zzHf.get(), 2);
    }

    protected zzam zzga() {
        return this.zzFD.zzga();
    }
}