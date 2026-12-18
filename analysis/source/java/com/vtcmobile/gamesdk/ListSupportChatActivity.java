package com.vtcmobile.gamesdk;

import android.content.Context;
import android.content.Intent;
import android.os.Bundle;
import android.support.v4.app.Fragment;
import android.util.AttributeSet;
import android.view.View;
import defpackage.ej;

/* JADX INFO: loaded from: classes.dex */
public class ListSupportChatActivity extends SDKBaseActivity {
    private static int b = 101;
    private static int c = 102;
    private String a;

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
        this.a = getIntent().getExtras().getString("chat_id");
        if (bundle == null) {
            try {
                int i = Integer.parseInt(this.a);
                if (i != -1) {
                    getSupportFragmentManager().beginTransaction().add(R.id.container, ej.a(i)).commit();
                }
            } catch (Exception e) {
            }
        }
    }

    @Override // android.support.v4.app.FragmentActivity, android.app.Activity
    protected void onActivityResult(int i, int i2, Intent intent) {
        super.onActivityResult(i, i2, intent);
        Fragment fragmentFindFragmentById = getSupportFragmentManager().findFragmentById(R.id.container);
        if ((fragmentFindFragmentById != null && i == b) || i == c) {
            ((ej) fragmentFindFragmentById).onActivityResult(i, i2, intent);
        }
    }
}