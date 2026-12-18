package com.vtcmobile.gamesdk;

import android.annotation.SuppressLint;
import android.content.Context;
import android.os.Bundle;
import android.support.v4.app.Fragment;
import android.support.v4.app.FragmentTransaction;
import android.text.TextUtils;
import android.util.AttributeSet;
import android.view.View;
import defpackage.fy;
import defpackage.hh;

/* JADX INFO: loaded from: classes.dex */
public class AuthenActivity extends SDKBaseActivity {
    private Bundle a;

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
            this.a = getIntent().getExtras();
            if (this.a != null && this.a.containsKey("com.vtcmobile.gamesdk.app.status")) {
                String string = this.a.getString("com.vtcmobile.gamesdk.app.status");
                if (TextUtils.equals(string, "InReview")) {
                    fy fyVar = new fy();
                    FragmentTransaction fragmentTransactionBeginTransaction = getSupportFragmentManager().beginTransaction();
                    fyVar.setArguments(this.a);
                    fragmentTransactionBeginTransaction.add(R.id.container, fyVar).commit();
                    return;
                }
                if (TextUtils.equals(string, "Release")) {
                    hh hhVar = new hh();
                    FragmentTransaction fragmentTransactionBeginTransaction2 = getSupportFragmentManager().beginTransaction();
                    hhVar.setArguments(this.a);
                    fragmentTransactionBeginTransaction2.add(R.id.container, hhVar).commit();
                    return;
                }
                return;
            }
            hh hhVar2 = new hh();
            FragmentTransaction fragmentTransactionBeginTransaction3 = getSupportFragmentManager().beginTransaction();
            hhVar2.setArguments(this.a);
            fragmentTransactionBeginTransaction3.add(R.id.container, hhVar2).commit();
        }
    }

    @Override // android.support.v4.app.FragmentActivity, android.app.Activity, android.support.v4.app.ActivityCompat.OnRequestPermissionsResultCallback
    @SuppressLint({"Override"})
    public void onRequestPermissionsResult(int i, String[] strArr, int[] iArr) {
        Fragment fragmentFindFragmentById;
        if (i == 108 && (fragmentFindFragmentById = getSupportFragmentManager().findFragmentById(R.id.container)) != null && (fragmentFindFragmentById instanceof hh)) {
            ((hh) fragmentFindFragmentById).onRequestPermissionsResult(i, strArr, iArr);
        }
    }
}