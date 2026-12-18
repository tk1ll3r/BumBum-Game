package com.vtcmobile.gamesdk;

import android.app.Activity;
import android.content.Context;
import android.content.res.Configuration;
import android.os.Bundle;
import android.support.annotation.Nullable;
import android.support.v4.app.FragmentActivity;
import android.text.TextUtils;
import android.util.AttributeSet;
import android.util.DisplayMetrics;
import android.view.View;
import defpackage.pp;

/* JADX INFO: loaded from: classes.dex */
public class SDKBaseActivity extends FragmentActivity {
    private String a;
    private DisplayMetrics b;
    private int c;
    private int d;

    @Override // android.support.v4.app.FragmentActivity, android.support.v4.app.BaseFragmentActivityHoneycomb, android.app.Activity, android.view.LayoutInflater.Factory2
    public /* bridge */ /* synthetic */ View onCreateView(View view, String str, Context context, AttributeSet attributeSet) {
        return super.onCreateView(view, str, context, attributeSet);
    }

    @Override // android.support.v4.app.FragmentActivity, android.support.v4.app.BaseFragmentActivityDonut, android.app.Activity, android.view.LayoutInflater.Factory
    public /* bridge */ /* synthetic */ View onCreateView(String str, Context context, AttributeSet attributeSet) {
        return super.onCreateView(str, context, attributeSet);
    }

    @Override // android.support.v4.app.FragmentActivity, android.support.v4.app.BaseFragmentActivityDonut, android.app.Activity
    protected void onCreate(@Nullable Bundle bundle) {
        super.onCreate(bundle);
        getWindow().setFlags(32, 32);
        this.a = pp.a((Activity) this);
        this.b = new DisplayMetrics();
        getWindowManager().getDefaultDisplay().getMetrics(this.b);
        this.c = this.b.widthPixels;
        this.d = this.b.heightPixels;
        requestWindowFeature(1);
        if (TextUtils.equals(this.a, "phone")) {
            setRequestedOrientation(1);
            super.setTheme(R.style.PhoneTheme);
            setContentView(R.layout.activity_base);
        } else {
            if (TextUtils.equals(this.a, "tablet10")) {
                if (getResources().getConfiguration().orientation == 1) {
                    setContentView(R.layout.activity_base);
                    getWindow().setLayout(this.c / 2, this.d / 3);
                    return;
                } else {
                    setContentView(R.layout.activity_base);
                    getWindow().setLayout(this.c / 3, (this.d * 2) / 3);
                    return;
                }
            }
            if (getResources().getConfiguration().orientation == 1) {
                setContentView(R.layout.activity_base);
                getWindow().setLayout((this.c * 2) / 3, (this.d * 2) / 3);
            } else {
                setContentView(R.layout.activity_base);
                getWindow().setLayout((this.c * 2) / 5, this.d - 50);
            }
        }
    }

    @Override // android.support.v4.app.FragmentActivity, android.app.Activity, android.content.ComponentCallbacks
    public void onConfigurationChanged(Configuration configuration) {
        super.onConfigurationChanged(configuration);
        this.a = pp.a((Activity) this);
        this.b = new DisplayMetrics();
        getWindowManager().getDefaultDisplay().getMetrics(this.b);
        this.c = this.b.widthPixels;
        this.d = this.b.heightPixels;
        if (TextUtils.equals(this.a, "phone")) {
            setRequestedOrientation(1);
            return;
        }
        if (TextUtils.equals(this.a, "tablet10")) {
            if (getResources().getConfiguration().orientation == 1) {
                getWindow().setLayout(this.c / 2, this.d / 3);
                return;
            } else {
                getWindow().setLayout(this.c / 3, (this.d * 2) / 3);
                return;
            }
        }
        if (getResources().getConfiguration().orientation == 1) {
            getWindow().setLayout((this.c * 2) / 3, (this.d * 2) / 3);
        } else {
            getWindow().setLayout((this.c * 2) / 5, this.d - 50);
        }
    }
}