package com.google.android.gms.analytics.internal;

import android.content.SharedPreferences;
import android.text.TextUtils;
import android.util.Pair;
import java.util.UUID;

/* JADX INFO: loaded from: classes.dex */
public class zzah extends zzd {
    private SharedPreferences zzIA;
    private long zzIB;
    private long zzIC;
    private final zza zzID;

    public final class zza {
        private final String mName;
        private final long zzIE;

        private zza(String str, long j) {
            com.google.android.gms.common.internal.zzv.zzbS(str);
            com.google.android.gms.common.internal.zzv.zzQ(j > 0);
            this.mName = str;
            this.zzIE = j;
        }

        private void zzjj() {
            long jCurrentTimeMillis = zzah.this.zzgG().currentTimeMillis();
            SharedPreferences.Editor editorEdit = zzah.this.zzIA.edit();
            editorEdit.remove(zzjo());
            editorEdit.remove(zzjp());
            editorEdit.putLong(zzjn(), jCurrentTimeMillis);
            editorEdit.commit();
        }

        private long zzjk() {
            long jZzjm = zzjm();
            if (jZzjm == 0) {
                return 0L;
            }
            return Math.abs(jZzjm - zzah.this.zzgG().currentTimeMillis());
        }

        private long zzjm() {
            return zzah.this.zzIA.getLong(zzjn(), 0L);
        }

        private String zzjn() {
            return this.mName + ":start";
        }

        private String zzjo() {
            return this.mName + ":count";
        }

        public void zzaS(String str) {
            if (zzjm() == 0) {
                zzjj();
            }
            if (str == null) {
                str = "";
            }
            synchronized (this) {
                long j = zzah.this.zzIA.getLong(zzjo(), 0L);
                if (j <= 0) {
                    SharedPreferences.Editor editorEdit = zzah.this.zzIA.edit();
                    editorEdit.putString(zzjp(), str);
                    editorEdit.putLong(zzjo(), 1L);
                    editorEdit.apply();
                    return;
                }
                boolean z = (UUID.randomUUID().getLeastSignificantBits() & Long.MAX_VALUE) < Long.MAX_VALUE / (j + 1);
                SharedPreferences.Editor editorEdit2 = zzah.this.zzIA.edit();
                if (z) {
                    editorEdit2.putString(zzjp(), str);
                }
                editorEdit2.putLong(zzjo(), j + 1);
                editorEdit2.apply();
            }
        }

        public Pair<String, Long> zzjl() {
            long jZzjk = zzjk();
            if (jZzjk < this.zzIE) {
                return null;
            }
            if (jZzjk > this.zzIE * 2) {
                zzjj();
                return null;
            }
            String string = zzah.this.zzIA.getString(zzjp(), null);
            long j = zzah.this.zzIA.getLong(zzjo(), 0L);
            zzjj();
            if (string == null || j <= 0) {
                return null;
            }
            return new Pair<>(string, Long.valueOf(j));
        }

        protected String zzjp() {
            return this.mName + ":value";
        }
    }

    protected zzah(zze zzeVar) {
        super(zzeVar);
        this.zzIC = -1L;
        this.zzID = new zza("monitoring", zzgI().zziv());
    }

    public void zzaR(String str) {
        zzgF();
        zzgR();
        SharedPreferences.Editor editorEdit = this.zzIA.edit();
        if (TextUtils.isEmpty(str)) {
            editorEdit.remove("installation_campaign");
        } else {
            editorEdit.putString("installation_campaign", str);
        }
        if (editorEdit.commit()) {
            return;
        }
        zzaI("Failed to commit campaign data");
    }

    @Override // com.google.android.gms.analytics.internal.zzd
    protected void zzgb() {
        this.zzIA = getContext().getSharedPreferences("com.google.android.gms.analytics.prefs", 0);
    }

    public long zzjd() {
        zzgF();
        zzgR();
        if (this.zzIB == 0) {
            long j = this.zzIA.getLong("first_run", 0L);
            if (j != 0) {
                this.zzIB = j;
            } else {
                long jCurrentTimeMillis = zzgG().currentTimeMillis();
                SharedPreferences.Editor editorEdit = this.zzIA.edit();
                editorEdit.putLong("first_run", jCurrentTimeMillis);
                if (!editorEdit.commit()) {
                    zzaI("Failed to commit first run time");
                }
                this.zzIB = jCurrentTimeMillis;
            }
        }
        return this.zzIB;
    }

    public zzai zzje() {
        return new zzai(zzgG(), zzjd());
    }

    public long zzjf() {
        zzgF();
        zzgR();
        if (this.zzIC == -1) {
            this.zzIC = this.zzIA.getLong("last_dispatch", 0L);
        }
        return this.zzIC;
    }

    public void zzjg() {
        zzgF();
        zzgR();
        long jCurrentTimeMillis = zzgG().currentTimeMillis();
        SharedPreferences.Editor editorEdit = this.zzIA.edit();
        editorEdit.putLong("last_dispatch", jCurrentTimeMillis);
        editorEdit.apply();
        this.zzIC = jCurrentTimeMillis;
    }

    public String zzjh() {
        zzgF();
        zzgR();
        String string = this.zzIA.getString("installation_campaign", null);
        if (TextUtils.isEmpty(string)) {
            return null;
        }
        return string;
    }

    public zza zzji() {
        return this.zzID;
    }
}