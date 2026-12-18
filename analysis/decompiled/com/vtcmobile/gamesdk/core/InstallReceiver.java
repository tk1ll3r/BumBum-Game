package com.vtcmobile.gamesdk.core;

import android.content.BroadcastReceiver;
import android.content.Context;
import android.content.Intent;
import android.text.TextUtils;
import android.util.Log;
import defpackage.ms;
import defpackage.mw;
import defpackage.pp;
import java.io.UnsupportedEncodingException;
import java.net.URLDecoder;
import java.util.HashMap;

/* JADX INFO: loaded from: classes.dex */
public class InstallReceiver extends BroadcastReceiver {
    static {
        InstallReceiver.class.getSimpleName();
        String[] strArr = {"utm_source", "utm_medium", "utm_term", "utm_content", "utm_campaign", "gclid"};
    }

    @Override // android.content.BroadcastReceiver
    public void onReceive(Context context, Intent intent) {
        String stringExtra;
        Log.d("InstallReceiver", "onReceive");
        try {
            if (intent.getExtras() != null) {
                HashMap map = new HashMap();
                if (intent.getAction().equals("com.android.vending.INSTALL_REFERRER") && (stringExtra = intent.getStringExtra("referrer")) != null && stringExtra.length() != 0) {
                    try {
                        String strDecode = URLDecoder.decode(stringExtra, "utf-8");
                        ms.a(context.getApplicationContext());
                        ms.a("INSTALL_RECEIVER", strDecode);
                        ms.a("INSTALL_RECEIVER");
                        ms.a("INSTALL_RECEIVER", "DATA", strDecode);
                        for (String str : strDecode.split("&")) {
                            String[] strArrSplit = str.split("=");
                            map.put(strArrSplit[0], strArrSplit[1]);
                        }
                        String strG = (String) map.get("utm_source");
                        if (TextUtils.isEmpty(strG)) {
                            strG = pp.g(context);
                        }
                        mw mwVarA = mw.a().a(context);
                        mwVarA.a(strG);
                        mwVarA.l(strDecode);
                    } catch (UnsupportedEncodingException e) {
                    }
                }
            }
        } catch (Exception e2) {
            e2.printStackTrace();
        }
    }
}