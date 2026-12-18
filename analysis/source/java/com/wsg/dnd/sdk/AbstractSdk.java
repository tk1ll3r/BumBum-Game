package com.wsg.dnd.sdk;

import android.app.Activity;
import android.content.Context;
import android.content.Intent;
import android.util.Log;
import android.widget.Toast;

/* JADX INFO: loaded from: classes.dex */
public abstract class AbstractSdk {
    public static final int ACTIVITY_ONDESTORY = 15;
    public static final int ACTIVITY_ONPAUSE = 8;
    public static final int ACTIVITY_ONRESTART = 17;
    public static final int ACTIVITY_ONRESUME = 9;
    public static final int ACTIVITY_ONSTART = 18;
    public static final int ACTIVITY_ONSTOP = 14;
    public static final int AREA_CODE = 20;
    public static final int BIND_ACCOUNT = 115;
    public static final int DOWNLOAD_FAIL = 13;
    public static final int DOWNLOAD_SUCCESS = 12;
    public static final boolean EXIT_GAME_BY_SDK = false;
    public static final int FINDPRICE = 19;
    public static final int GIFT_CODE = 11;
    public static final int HIDE_WIDGET = 7;
    public static final int INVITE_FRIENDS = 24;
    public static final int LOGIN = 1;
    public static final int LOGOUT = 6;
    public static final boolean OPEN_SDK = true;
    public static final int PAYMENT = 2;
    public static final int PAY_OK = 113;
    public static final int PLAYER_UPGRADE = 114;
    public static final int SDK_EXIT_GAME = 16;
    public static final int SELECT_SERVER = 5;
    public static final int SHARE = 10;
    public static final int SHOW_USER_CENTER = 3;
    public static final int SHOW_WIDGET = 4;
    public static final String SPLIT_CHAR = "[|]";
    public static final String SPLIT_CHAR2 = ",";
    public static boolean DEBUG = false;
    private static String TAG = null;
    public static Context context = null;
    public static Activity activity = null;

    public abstract void activityOnDestory(String str);

    public abstract void activityOnPause(String str);

    public abstract void activityOnRestart(String str);

    public abstract void activityOnResult(int i, int i2, Intent intent);

    public abstract void activityOnResume(String str);

    public abstract void activityOnStart(String str);

    public abstract void activityOnStop(String str);

    public abstract void bindAccount(String str);

    public abstract void doLogin(String str);

    public abstract void doLogout(String str);

    public abstract void doPayment(String str);

    public abstract void downloadFail(String str);

    public abstract void downloadSuccess(String str);

    public abstract void exitGame(String str);

    public abstract void findPrice(String str);

    public abstract void getAreaCode(String str);

    public abstract void giftCode(String str);

    public abstract void hideWidget(String str);

    public abstract void init();

    public abstract void inviteFriends(String str);

    public abstract void palyerUpgrade(String str);

    public abstract void payOk(String str);

    public abstract void selectServer(String str);

    public abstract void share(String str);

    public abstract void showUserCenter(String str);

    public abstract void showWidget(String str);

    public void dlog(String log) {
        if (DEBUG) {
            if (TAG == null) {
                TAG = getClass().getName();
                if (TAG != null) {
                    String[] temp = TAG.split("[.]");
                    TAG = temp[temp.length - 1];
                }
            }
            if (TAG == null) {
                TAG = "DEFAULT_SDK";
                Log.d(TAG, log);
            } else {
                Log.d(TAG, log);
            }
        }
    }

    public void setContext(Context context2) {
        context = context2;
        activity = (Activity) context2;
    }

    public void callFun(final int type, final String params) {
        if (activity != null) {
            activity.runOnUiThread(new Runnable() { // from class: com.wsg.dnd.sdk.AbstractSdk.1
                @Override // java.lang.Runnable
                public void run() {
                    AbstractSdk.this.runFunByType(type, params);
                }
            });
        } else {
            runFunByType(type, params);
        }
    }

    protected void runFunByType(int type, String params) {
        switch (type) {
            case 1:
                doLogin(params);
                break;
            case 2:
                doPayment(params);
                break;
            case 3:
                showUserCenter(params);
                break;
            case 4:
                showWidget(params);
                break;
            case 5:
                selectServer(params);
                break;
            case 6:
                doLogout(params);
                break;
            case 7:
                hideWidget(params);
                break;
            case 8:
                activityOnPause(params);
                break;
            case 9:
                activityOnResume(params);
                break;
            case 10:
                share(params);
                break;
            case 11:
                giftCode(params);
                break;
            case 14:
                activityOnStop(params);
                break;
            case 15:
                activityOnDestory(params);
                break;
            case 16:
                exitGame(params);
                break;
            case 17:
                activityOnRestart(params);
                break;
            case 18:
                activityOnStart(params);
                break;
            case 19:
                findPrice(params);
                break;
            case 20:
                getAreaCode(params);
                break;
            case 24:
                inviteFriends(params);
                break;
            case 113:
                payOk(params);
                break;
            case 114:
                palyerUpgrade(params);
                break;
            case 115:
                bindAccount(params);
                break;
        }
    }

    public static void showToast(String msg) {
        try {
            Toast.makeText(context, msg, 1).show();
        } catch (Exception e) {
            e.printStackTrace();
        }
    }
}