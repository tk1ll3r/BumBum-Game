package com.vtcmobile.gamesdk;

import android.app.Activity;
import android.content.Context;
import android.content.Intent;
import android.content.res.Configuration;
import android.os.Bundle;
import android.support.v4.app.Fragment;
import android.support.v4.app.FragmentActivity;
import android.support.v4.app.FragmentPagerAdapter;
import android.support.v4.view.ViewPager;
import android.text.TextUtils;
import android.util.AttributeSet;
import android.util.DisplayMetrics;
import android.view.View;
import com.vtcmobile.gamesdk.widgets.TabPageIndicator;
import defpackage.b;
import defpackage.ll;
import defpackage.mw;
import defpackage.ov;
import defpackage.pp;

/* JADX INFO: loaded from: classes.dex */
public class UserInfoActivity extends FragmentActivity {
    private static final String[] a = {"TÀI KHOẢN", "GIAO DỊCH", "KẾT NỐI"};
    private String b;
    private DisplayMetrics c;
    private int d;
    private int e;
    private FragmentPagerAdapter f;
    private ViewPager g;
    private TabPageIndicator h;

    @Override // android.support.v4.app.FragmentActivity, android.support.v4.app.BaseFragmentActivityHoneycomb, android.app.Activity, android.view.LayoutInflater.Factory2
    public /* bridge */ /* synthetic */ View onCreateView(View view, String str, Context context, AttributeSet attributeSet) {
        return super.onCreateView(view, str, context, attributeSet);
    }

    @Override // android.support.v4.app.FragmentActivity, android.support.v4.app.BaseFragmentActivityDonut, android.app.Activity, android.view.LayoutInflater.Factory
    public /* bridge */ /* synthetic */ View onCreateView(String str, Context context, AttributeSet attributeSet) {
        return super.onCreateView(str, context, attributeSet);
    }

    @Override // android.support.v4.app.FragmentActivity, android.support.v4.app.BaseFragmentActivityDonut, android.app.Activity
    protected void onCreate(Bundle bundle) {
        super.onCreate(bundle);
        getWindow().setFlags(32, 32);
        this.b = pp.a((Activity) this);
        this.c = new DisplayMetrics();
        getWindowManager().getDefaultDisplay().getMetrics(this.c);
        this.d = this.c.widthPixels;
        this.e = this.c.heightPixels;
        requestWindowFeature(1);
        if (TextUtils.equals(this.b, "phone")) {
            setRequestedOrientation(1);
            super.setTheme(R.style.PhoneTheme);
            setContentView(R.layout.activity_user_info);
        } else if (TextUtils.equals(this.b, "tablet10")) {
            if (getResources().getConfiguration().orientation == 1) {
                setContentView(R.layout.activity_user_info);
                getWindow().setLayout(this.d / 2, this.e / 3);
            } else {
                setContentView(R.layout.activity_user_info);
                getWindow().setLayout(this.d / 3, (this.e * 2) / 3);
            }
        } else if (getResources().getConfiguration().orientation == 1) {
            setContentView(R.layout.activity_user_info);
            getWindow().setLayout((this.d * 2) / 3, (this.e * 2) / 3);
        } else {
            setContentView(R.layout.activity_user_info);
            getWindow().setLayout((this.d * 2) / 5, this.e - 50);
        }
        int iL = mw.a().a(this).l();
        if (iL == 0 || iL == 2) {
            this.f = new b(this, getSupportFragmentManager());
            this.g = (ViewPager) findViewById(R.id.pager);
            this.g.setOffscreenPageLimit(1);
            this.g.setAdapter(this.f);
            this.h = (TabPageIndicator) findViewById(R.id.indicator);
            if (this.g != null) {
                this.h.setViewPager(this.g);
                return;
            }
            return;
        }
        if (iL == 1) {
            Intent intent = new Intent(this, (Class<?>) QuickLoginUserUpdateActivity.class);
            intent.putExtra("com.vtcmobile.gamesdk.acc.type", ov.b);
            startActivity(intent);
            finish();
        }
    }

    @Override // android.support.v4.app.FragmentActivity, android.app.Activity
    protected void onActivityResult(int i, int i2, Intent intent) {
        Fragment fragmentFindFragmentById;
        super.onActivityResult(i, i2, intent);
        if ((i == 101 || i == 102) && (fragmentFindFragmentById = getSupportFragmentManager().findFragmentById(R.id.container)) != null && (fragmentFindFragmentById instanceof ll)) {
            ((ll) fragmentFindFragmentById).onActivityResult(i, i2, intent);
        }
    }

    @Override // android.support.v4.app.FragmentActivity, android.app.Activity, android.content.ComponentCallbacks
    public void onConfigurationChanged(Configuration configuration) {
        super.onConfigurationChanged(configuration);
        this.b = pp.a((Activity) this);
        this.c = new DisplayMetrics();
        getWindowManager().getDefaultDisplay().getMetrics(this.c);
        this.d = this.c.widthPixels;
        this.e = this.c.heightPixels;
        if (TextUtils.equals(this.b, "phone")) {
            setRequestedOrientation(1);
        } else if (TextUtils.equals(this.b, "tablet10")) {
            if (getResources().getConfiguration().orientation == 1) {
                getWindow().setLayout(this.d / 2, this.e / 3);
            } else {
                getWindow().setLayout(this.d / 3, (this.e * 2) / 3);
            }
        } else if (getResources().getConfiguration().orientation == 1) {
            getWindow().setLayout((this.d * 2) / 3, (this.e * 2) / 3);
        } else {
            getWindow().setLayout((this.d * 2) / 5, this.e - 50);
        }
        this.f = new b(this, getSupportFragmentManager());
        this.g = (ViewPager) findViewById(R.id.pager);
        this.g.setOffscreenPageLimit(1);
        this.g.setAdapter(this.f);
        this.h = (TabPageIndicator) findViewById(R.id.indicator);
        if (this.g != null) {
            this.h.setViewPager(this.g);
        }
    }
}