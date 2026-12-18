package com.google.android.gms.analytics;

import android.net.Uri;
import android.text.TextUtils;
import com.facebook.share.internal.ShareConstants;
import com.google.android.gms.analytics.ecommerce.Product;
import com.google.android.gms.analytics.ecommerce.ProductAction;
import com.google.android.gms.analytics.ecommerce.Promotion;
import com.google.android.gms.analytics.internal.zzaa;
import com.google.android.gms.analytics.internal.zzal;
import com.google.android.gms.analytics.internal.zze;
import com.google.android.gms.analytics.internal.zzg;
import com.google.android.gms.common.internal.zzv;
import com.google.android.gms.internal.zzgm;
import com.google.android.gms.internal.zzgn;
import com.google.android.gms.internal.zzgo;
import com.google.android.gms.internal.zzgp;
import com.google.android.gms.internal.zzkg;
import com.google.android.gms.internal.zzkm;
import com.google.android.gms.internal.zzkp;
import com.google.android.gms.internal.zzkq;
import com.google.android.gms.internal.zzkr;
import com.google.android.gms.internal.zzks;
import com.google.android.gms.internal.zzkt;
import com.google.android.gms.internal.zzku;
import com.google.android.gms.internal.zzkv;
import com.google.android.gms.internal.zzkw;
import com.google.android.gms.internal.zzkx;
import java.text.DecimalFormat;
import java.util.HashMap;
import java.util.Iterator;
import java.util.List;
import java.util.Map;

/* JADX INFO: loaded from: classes.dex */
public class zzb extends com.google.android.gms.analytics.internal.zzc implements zzkm {
    private static DecimalFormat zzEl;
    private final zze zzEb;
    private final String zzEm;
    private final Uri zzEn;
    private final boolean zzEo;
    private final boolean zzEp;

    public zzb(zze zzeVar, String str) {
        this(zzeVar, str, true, false);
    }

    public zzb(zze zzeVar, String str, boolean z, boolean z2) {
        super(zzeVar);
        zzv.zzbS(str);
        this.zzEb = zzeVar;
        this.zzEm = str;
        this.zzEo = z;
        this.zzEp = z2;
        this.zzEn = zzav(this.zzEm);
    }

    static String zza(double d) {
        if (zzEl == null) {
            zzEl = new DecimalFormat("0.######");
        }
        return zzEl.format(d);
    }

    private static void zza(Map<String, String> map, String str, double d) {
        if (d != 0.0d) {
            map.put(str, zza(d));
        }
    }

    private static void zza(Map<String, String> map, String str, int i, int i2) {
        if (i <= 0 || i2 <= 0) {
            return;
        }
        map.put(str, i + "x" + i2);
    }

    private static void zza(Map<String, String> map, String str, String str2) {
        if (TextUtils.isEmpty(str2)) {
            return;
        }
        map.put(str, str2);
    }

    private static void zza(Map<String, String> map, String str, boolean z) {
        if (z) {
            map.put(str, "1");
        }
    }

    static Uri zzav(String str) {
        zzv.zzbS(str);
        Uri.Builder builder = new Uri.Builder();
        builder.scheme(ShareConstants.MEDIA_URI);
        builder.authority("google-analytics.com");
        builder.path(str);
        return builder.build();
    }

    public static Map<String, String> zzc(zzkg zzkgVar) {
        HashMap map = new HashMap();
        zzgo zzgoVar = (zzgo) zzkgVar.zzd(zzgo.class);
        if (zzgoVar != null) {
            for (Map.Entry<String, Object> entry : zzgoVar.zzgj().entrySet()) {
                String strZze = zze(entry.getValue());
                if (strZze != null) {
                    map.put(entry.getKey(), strZze);
                }
            }
        }
        zzgp zzgpVar = (zzgp) zzkgVar.zzd(zzgp.class);
        if (zzgpVar != null) {
            zza(map, "t", zzgpVar.zzgk());
            zza(map, "cid", zzgpVar.getClientId());
            zza(map, "uid", zzgpVar.zzgl());
            zza(map, "sc", zzgpVar.zzgo());
            zza(map, "sf", zzgpVar.zzgq());
            zza(map, "ni", zzgpVar.zzgp());
            zza(map, "adid", zzgpVar.zzgm());
            zza(map, "ate", zzgpVar.zzgn());
        }
        zzkv zzkvVar = (zzkv) zzkgVar.zzd(zzkv.class);
        if (zzkvVar != null) {
            zza(map, "cd", zzkvVar.zzuL());
            zza(map, "a", zzkvVar.zzaJ());
            zza(map, "dr", zzkvVar.zzuO());
        }
        zzkt zzktVar = (zzkt) zzkgVar.zzd(zzkt.class);
        if (zzktVar != null) {
            zza(map, "ec", zzktVar.zzuI());
            zza(map, "ea", zzktVar.getAction());
            zza(map, "el", zzktVar.getLabel());
            zza(map, "ev", zzktVar.getValue());
        }
        zzkq zzkqVar = (zzkq) zzkgVar.zzd(zzkq.class);
        if (zzkqVar != null) {
            zza(map, "cn", zzkqVar.getName());
            zza(map, "cs", zzkqVar.getSource());
            zza(map, "cm", zzkqVar.zzut());
            zza(map, "ck", zzkqVar.zzuu());
            zza(map, "cc", zzkqVar.getContent());
            zza(map, "ci", zzkqVar.getId());
            zza(map, "anid", zzkqVar.zzuv());
            zza(map, "gclid", zzkqVar.zzuw());
            zza(map, "dclid", zzkqVar.zzux());
            zza(map, "aclid", zzkqVar.zzuy());
        }
        zzku zzkuVar = (zzku) zzkgVar.zzd(zzku.class);
        if (zzkuVar != null) {
            zza(map, "exd", zzkuVar.getDescription());
            zza(map, "exf", zzkuVar.zzuJ());
        }
        zzkw zzkwVar = (zzkw) zzkgVar.zzd(zzkw.class);
        if (zzkwVar != null) {
            zza(map, "sn", zzkwVar.zzuS());
            zza(map, "sa", zzkwVar.getAction());
            zza(map, "st", zzkwVar.getTarget());
        }
        zzkx zzkxVar = (zzkx) zzkgVar.zzd(zzkx.class);
        if (zzkxVar != null) {
            zza(map, "utv", zzkxVar.zzuT());
            zza(map, "utt", zzkxVar.getTimeInMillis());
            zza(map, "utc", zzkxVar.zzuI());
            zza(map, "utl", zzkxVar.getLabel());
        }
        zzgm zzgmVar = (zzgm) zzkgVar.zzd(zzgm.class);
        if (zzgmVar != null) {
            for (Map.Entry<Integer, String> entry2 : zzgmVar.zzgh().entrySet()) {
                String strZzF = zzc.zzF(entry2.getKey().intValue());
                if (!TextUtils.isEmpty(strZzF)) {
                    map.put(strZzF, entry2.getValue());
                }
            }
        }
        zzgn zzgnVar = (zzgn) zzkgVar.zzd(zzgn.class);
        if (zzgnVar != null) {
            for (Map.Entry<Integer, Double> entry3 : zzgnVar.zzgi().entrySet()) {
                String strZzH = zzc.zzH(entry3.getKey().intValue());
                if (!TextUtils.isEmpty(strZzH)) {
                    map.put(strZzH, zza(entry3.getValue().doubleValue()));
                }
            }
        }
        zzks zzksVar = (zzks) zzkgVar.zzd(zzks.class);
        if (zzksVar != null) {
            ProductAction productActionZzuE = zzksVar.zzuE();
            if (productActionZzuE != null) {
                for (Map.Entry<String, String> entry4 : productActionZzuE.build().entrySet()) {
                    if (entry4.getKey().startsWith("&")) {
                        map.put(entry4.getKey().substring(1), entry4.getValue());
                    } else {
                        map.put(entry4.getKey(), entry4.getValue());
                    }
                }
            }
            Iterator<Promotion> it = zzksVar.zzuH().iterator();
            int i = 1;
            while (it.hasNext()) {
                map.putAll(it.next().zzaC(zzc.zzL(i)));
                i++;
            }
            Iterator<Product> it2 = zzksVar.zzuF().iterator();
            int i2 = 1;
            while (it2.hasNext()) {
                map.putAll(it2.next().zzaC(zzc.zzJ(i2)));
                i2++;
            }
            int i3 = 1;
            for (Map.Entry<String, List<Product>> entry5 : zzksVar.zzuG().entrySet()) {
                List<Product> value = entry5.getValue();
                String strZzO = zzc.zzO(i3);
                Iterator<Product> it3 = value.iterator();
                int i4 = 1;
                while (it3.hasNext()) {
                    map.putAll(it3.next().zzaC(strZzO + zzc.zzM(i4)));
                    i4++;
                }
                if (!TextUtils.isEmpty(entry5.getKey())) {
                    map.put(strZzO + "nm", entry5.getKey());
                }
                i3++;
            }
        }
        zzkr zzkrVar = (zzkr) zzkgVar.zzd(zzkr.class);
        if (zzkrVar != null) {
            zza(map, "ul", zzkrVar.getLanguage());
            zza(map, "sd", zzkrVar.zzuz());
            zza(map, "sr", zzkrVar.zzuA(), zzkrVar.zzuB());
            zza(map, "vp", zzkrVar.zzuC(), zzkrVar.zzuD());
        }
        zzkp zzkpVar = (zzkp) zzkgVar.zzd(zzkp.class);
        if (zzkpVar != null) {
            zza(map, "an", zzkpVar.zziE());
            zza(map, "aid", zzkpVar.zzqT());
            zza(map, "aiid", zzkpVar.zzus());
            zza(map, "av", zzkpVar.zziG());
        }
        return map;
    }

    private static String zze(Object obj) {
        if (obj == null) {
            return null;
        }
        if (obj instanceof String) {
            String str = (String) obj;
            if (TextUtils.isEmpty(str)) {
                return null;
            }
            return str;
        }
        if (obj instanceof Double) {
            Double d = (Double) obj;
            if (d.doubleValue() != 0.0d) {
                return zza(d.doubleValue());
            }
            return null;
        }
        if (!(obj instanceof Boolean)) {
            return String.valueOf(obj);
        }
        if (obj != Boolean.FALSE) {
            return "1";
        }
        return null;
    }

    private static String zzy(Map<String, String> map) {
        StringBuilder sb = new StringBuilder();
        for (Map.Entry<String, String> entry : map.entrySet()) {
            if (sb.length() != 0) {
                sb.append(", ");
            }
            sb.append(entry.getKey());
            sb.append("=");
            sb.append(entry.getValue());
        }
        return sb.toString();
    }

    @Override // com.google.android.gms.internal.zzkm
    public void zzb(zzkg zzkgVar) {
        zzv.zzr(zzkgVar);
        zzv.zzb(zzkgVar.zzue(), "Can't deliver not submitted measurement");
        zzv.zzbJ("deliver should be called on worker thread");
        zzkg zzkgVarZztZ = zzkgVar.zztZ();
        zzgp zzgpVar = (zzgp) zzkgVarZztZ.zze(zzgp.class);
        if (TextUtils.isEmpty(zzgpVar.zzgk())) {
            zzgH().zze(zzc(zzkgVarZztZ), "Ignoring measurement without type");
            return;
        }
        if (TextUtils.isEmpty(zzgpVar.getClientId())) {
            zzgH().zze(zzc(zzkgVarZztZ), "Ignoring measurement without client id");
            return;
        }
        if (this.zzEb.zzgV().getAppOptOut()) {
            return;
        }
        double dZzgq = zzgpVar.zzgq();
        if (zzal.zza(dZzgq, zzgpVar.getClientId())) {
            zzb("Sampling enabled. Hit sampled out. sampling rate", Double.valueOf(dZzgq));
            return;
        }
        Map<String, String> mapZzc = zzc(zzkgVarZztZ);
        mapZzc.put("v", "1");
        mapZzc.put("_v", "ma4.5.0");
        mapZzc.put("tid", this.zzEm);
        if (this.zzEb.zzgV().isDryRunEnabled()) {
            zzc("Dry run is enabled. GoogleAnalytics would have sent", zzy(mapZzc));
            return;
        }
        HashMap map = new HashMap();
        zzal.zzb(map, "uid", zzgpVar.zzgl());
        zzkp zzkpVar = (zzkp) zzkgVar.zzd(zzkp.class);
        if (zzkpVar != null) {
            zzal.zzb(map, "an", zzkpVar.zziE());
            zzal.zzb(map, "aid", zzkpVar.zzqT());
            zzal.zzb(map, "av", zzkpVar.zziG());
            zzal.zzb(map, "aiid", zzkpVar.zzus());
        }
        mapZzc.put("_s", String.valueOf(zzfZ().zza(new zzg(0L, zzgpVar.getClientId(), this.zzEm, !TextUtils.isEmpty(zzgpVar.zzgm()), 0L, map))));
        zzfZ().zza(new zzaa(zzgH(), mapZzc, zzkgVar.zzuc(), true));
    }

    @Override // com.google.android.gms.internal.zzkm
    public Uri zzfR() {
        return this.zzEn;
    }
}