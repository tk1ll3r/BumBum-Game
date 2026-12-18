package defpackage;

import android.support.v4.app.Fragment;
import android.support.v4.app.FragmentManager;
import android.support.v4.app.FragmentPagerAdapter;
import com.vtcmobile.gamesdk.UserInfoActivity;

/* JADX INFO: loaded from: classes.dex */
public final class b extends FragmentPagerAdapter {
    public b(UserInfoActivity userInfoActivity, FragmentManager fragmentManager) {
        super(fragmentManager);
    }

    @Override // android.support.v4.app.FragmentPagerAdapter
    public final Fragment getItem(int i) {
        if (i == 0) {
            return new ll();
        }
        if (i == 1) {
            return new kk();
        }
        if (i == 2) {
            return new eu();
        }
        return null;
    }

    @Override // android.support.v4.view.PagerAdapter
    public final CharSequence getPageTitle(int i) {
        return UserInfoActivity.a[i % UserInfoActivity.a.length];
    }

    @Override // android.support.v4.view.PagerAdapter
    public final int getCount() {
        return UserInfoActivity.a.length;
    }
}