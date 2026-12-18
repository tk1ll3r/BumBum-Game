package com.vtcmobile.gamesdk;

import android.content.Context;
import android.content.Intent;
import android.os.Bundle;
import android.support.v4.app.Fragment;
import android.util.AttributeSet;
import android.view.View;
import defpackage.Cif;
import defpackage.fl;
import defpackage.mw;
import defpackage.ov;

/* JADX INFO: loaded from: classes.dex */
public class PaymentActivity extends SDKBaseActivity {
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
        Bundle extras = getIntent().getExtras();
        int iL = mw.a().a(this).l();
        if (iL == 0 || iL == 2) {
            Cif cif = new Cif();
            cif.setArguments(extras);
            getSupportFragmentManager().beginTransaction().add(R.id.container, cif).commit();
        } else if (iL == 1) {
            Intent intent = new Intent(this, (Class<?>) QuickLoginUserUpdateActivity.class);
            intent.putExtras(extras);
            intent.putExtra("com.vtcmobile.gamesdk.acc.type", ov.c);
            startActivity(intent);
            finish();
        }
    }

    @Override // android.support.v4.app.FragmentActivity, android.app.Activity
    protected void onActivityResult(int i, int i2, Intent intent) {
        super.onActivityResult(i, i2, intent);
        Fragment fragmentFindFragmentById = getSupportFragmentManager().findFragmentById(R.id.container);
        if (fragmentFindFragmentById instanceof fl) {
            ((fl) fragmentFindFragmentById).onActivityResult(i, i2, intent);
        }
    }
}