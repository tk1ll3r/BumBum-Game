package defpackage;

import android.support.v4.app.Fragment;
import android.support.v4.app.FragmentManager;
import android.support.v4.app.FragmentStatePagerAdapter;
import com.vtcmobile.gamesdk.FloatActivity;

/* JADX INFO: loaded from: classes.dex */
public final class a extends FragmentStatePagerAdapter {
    public a(FloatActivity floatActivity, FragmentManager fragmentManager) {
        super(fragmentManager);
    }

    @Override // android.support.v4.app.FragmentStatePagerAdapter
    public final Fragment getItem(int i) {
        if (i == 0) {
            return new gs();
        }
        if (i == 1) {
            return new gl();
        }
        return null;
    }

    @Override // android.support.v4.view.PagerAdapter
    public final CharSequence getPageTitle(int i) {
        return FloatActivity.CONTENT[i % FloatActivity.CONTENT.length];
    }

    @Override // android.support.v4.view.PagerAdapter
    public final int getCount() {
        return FloatActivity.CONTENT.length;
    }
}