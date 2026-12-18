package com.vtcmobile.gamesdk;

import android.content.Context;
import android.os.Bundle;
import android.support.v4.app.FragmentTransaction;
import android.util.AttributeSet;
import android.view.View;
import defpackage.cj;
import defpackage.kn;

/* JADX INFO: loaded from: classes.dex */
public class AddIDActivity extends SDKBaseActivity {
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
                this.a = getIntent().getBooleanExtra("is_update_id", false);
                if (!this.a) {
                    cj cjVar = new cj();
                    FragmentTransaction fragmentTransactionBeginTransaction = getSupportFragmentManager().beginTransaction();
                    fragmentTransactionBeginTransaction.add(R.id.container, cjVar);
                    fragmentTransactionBeginTransaction.commit();
                } else {
                    kn knVar = new kn();
                    FragmentTransaction fragmentTransactionBeginTransaction2 = getSupportFragmentManager().beginTransaction();
                    fragmentTransactionBeginTransaction2.add(R.id.container, knVar);
                    fragmentTransactionBeginTransaction2.commit();
                }
            } catch (Exception e) {
            }
        }
    }
}