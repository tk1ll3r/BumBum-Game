package com.vtcmobile.gamesdk;

import android.content.Context;
import android.os.Bundle;
import android.support.v4.app.FragmentTransaction;
import android.util.AttributeSet;
import android.view.View;
import defpackage.db;
import defpackage.dj;
import defpackage.dk;
import defpackage.ok;

/* JADX INFO: loaded from: classes.dex */
public class AdvanceSecurityActivity extends SDKBaseActivity {
    private boolean a;

    @Override // com.vtcmobile.gamesdk.SDKBaseActivity, android.support.v4.app.FragmentActivity, android.support.v4.app.BaseFragmentActivityHoneycomb, android.app.Activity, android.view.LayoutInflater.Factory2
    public /* bridge */ /* synthetic */ View onCreateView(View view, String str, Context context, AttributeSet attributeSet) {
        return super.onCreateView(view, str, context, attributeSet);
    }

    @Override // com.vtcmobile.gamesdk.SDKBaseActivity, android.support.v4.app.FragmentActivity, android.support.v4.app.BaseFragmentActivityDonut, android.app.Activity, android.view.LayoutInflater.Factory
    public /* bridge */ /* synthetic */ View onCreateView(String str, Context context, AttributeSet attributeSet) {
        return super.onCreateView(str, context, attributeSet);
    }

    @Override // com.vtcmobile.gamesdk.SDKBaseActivity, android.support.v4.app.FragmentActivity, android.support.v4.app.BaseFragmentActivityDonut, android.app.Activity
    protected void onCreate(Bundle bundle) {
        super.onCreate(bundle);
        if (bundle == null) {
            try {
                Bundle extras = getIntent().getExtras();
                if (extras != null && extras.containsKey("is_foreigner") && extras.containsKey("com.vtcmobile.gamesdk.user")) {
                    ok okVar = (ok) extras.get("com.vtcmobile.gamesdk.user");
                    if (okVar != null && okVar.i.booleanValue()) {
                        this.a = extras.getBoolean("is_foreigner");
                        if (!this.a) {
                            dk dkVar = new dk();
                            FragmentTransaction fragmentTransactionBeginTransaction = getSupportFragmentManager().beginTransaction();
                            dkVar.setArguments(extras);
                            fragmentTransactionBeginTransaction.add(R.id.container, dkVar);
                            fragmentTransactionBeginTransaction.commit();
                        } else {
                            db dbVar = new db();
                            FragmentTransaction fragmentTransactionBeginTransaction2 = getSupportFragmentManager().beginTransaction();
                            dbVar.setArguments(extras);
                            fragmentTransactionBeginTransaction2.add(R.id.container, dbVar);
                            fragmentTransactionBeginTransaction2.commit();
                        }
                    } else {
                        dj djVar = new dj();
                        FragmentTransaction fragmentTransactionBeginTransaction3 = getSupportFragmentManager().beginTransaction();
                        djVar.setArguments(extras);
                        fragmentTransactionBeginTransaction3.add(R.id.container, djVar);
                        fragmentTransactionBeginTransaction3.commit();
                    }
                }
            } catch (Exception e) {
            }
        }
    }
}