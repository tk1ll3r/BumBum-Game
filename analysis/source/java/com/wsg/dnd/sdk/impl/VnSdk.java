package com.wsg.dnd.sdk.impl;

import android.content.Intent;
import android.content.IntentFilter;
import android.support.v4.content.LocalBroadcastManager;
import android.util.Log;
import com.vtcmobile.gamesdk.callback.OnInviteFBListener;
import com.vtcmobile.gamesdk.callback.OnPublishFBFeedListener;
import com.vtcmobile.gamesdk.common.ScoinAction;
import com.vtcmobile.gamesdk.core.ScoinGameSDK;
import com.vtcmobile.gamesdk.core.ScoinReceiver;
import com.vtcmobile.gamesdk.models.ScoinSession;
import com.vtcmobile.gamesdk.models.ScoinTransResult;
import com.wsg.dnd.sdk.AbstractSdk;
import org.cocos2dx.lib.Cocos2dxHelper;

/* JADX INFO: loaded from: classes.dex */
public class VnSdk extends AbstractSdk {
    private static final String SELFTAG = VnSdk.class.getName();
    private ScoinGameSDK sdk;
    private String apiKey = "48c970d44ca0c856c00b2284cd723b4b";
    private String sandboxApiKey = "31163e35c1218cfefc9e7e9a74eaac52";
    private LoginReceiver loginReceiver = null;

    @Override // com.wsg.dnd.sdk.AbstractSdk
    public void init() {
        DEBUG = false;
        this.loginReceiver = new LoginReceiver();
        IntentFilter filter = new IntentFilter();
        filter.addAction(ScoinAction.LOGIN_SUCCESS_ACTION);
        filter.addAction(ScoinAction.LOGOUT_SUCCESS_ACTION);
        LocalBroadcastManager.getInstance(activity).registerReceiver(this.loginReceiver, filter);
        this.sdk = ScoinGameSDK.getInstance().init(activity, true, this.apiKey, this.sandboxApiKey);
        this.sdk.setAutoLogin(false);
        this.sdk.trackFBInstall(activity);
        this.sdk.trackAppFlyerInstall(activity);
    }

    @Override // com.wsg.dnd.sdk.AbstractSdk
    public void doLogin(String params) {
        Log.i(SELFTAG, "doLogin : " + params);
        if (params != null && params.equals("VN-LOGIN")) {
            this.sdk.manualLogin();
        }
    }

    @Override // com.wsg.dnd.sdk.AbstractSdk
    public void showUserCenter(String params) {
        Log.i(SELFTAG, "showUserCenter : " + params);
        this.sdk.showUserInfo();
    }

    @Override // com.wsg.dnd.sdk.AbstractSdk
    public void showWidget(String params) {
    }

    @Override // com.wsg.dnd.sdk.AbstractSdk
    public void hideWidget(String params) {
    }

    @Override // com.wsg.dnd.sdk.AbstractSdk
    public void doLogout(String params) {
        Log.i(SELFTAG, "doLogout : " + params);
        this.sdk.logout(false);
    }

    @Override // com.wsg.dnd.sdk.AbstractSdk
    public void doPayment(String params) {
        Log.i(SELFTAG, "doPayment : " + params);
        String[] values = null;
        try {
            values = params.split("[|]");
        } catch (Exception e) {
        }
        if (values != null && values.length >= 2) {
            this.sdk.makePayment(params);
        }
    }

    @Override // com.wsg.dnd.sdk.AbstractSdk
    public void selectServer(String params) {
    }

    @Override // com.wsg.dnd.sdk.AbstractSdk
    public void share(String params) {
        Log.i(SELFTAG, "vnFbShare " + params);
        String[] values = null;
        try {
            values = params.split("[|]");
        } catch (Exception e) {
        }
        if (values != null && values.length >= 4) {
            String thumbnailLink = values[0];
            String name = values[1];
            String description = values[2];
            String contentLink = values[3];
            this.sdk.publishFacebookFeed(name, description, thumbnailLink, contentLink, activity, new OnPublishFBFeedListener() { // from class: com.wsg.dnd.sdk.impl.VnSdk.1
                @Override // com.vtcmobile.gamesdk.callback.OnPublishFBFeedListener
                public void onSuccess(String arg0) {
                    Log.i(VnSdk.SELFTAG, "vnFbShare onSuccess arg0 : " + arg0);
                }

                @Override // com.vtcmobile.gamesdk.callback.OnPublishFBFeedListener
                public void onError(String arg0) {
                    Log.i(VnSdk.SELFTAG, "vnFbShare onError arg0 : " + arg0);
                }
            });
        }
    }

    @Override // com.wsg.dnd.sdk.AbstractSdk
    public void giftCode(String params) {
    }

    @Override // com.wsg.dnd.sdk.AbstractSdk
    public void activityOnPause(String params) {
    }

    @Override // com.wsg.dnd.sdk.AbstractSdk
    public void activityOnResume(String params) {
    }

    @Override // com.wsg.dnd.sdk.AbstractSdk
    public void activityOnStop(String params) {
    }

    @Override // com.wsg.dnd.sdk.AbstractSdk
    public void activityOnRestart(String params) {
    }

    @Override // com.wsg.dnd.sdk.AbstractSdk
    public void activityOnStart(String params) {
    }

    @Override // com.wsg.dnd.sdk.AbstractSdk
    public void exitGame(String params) {
    }

    @Override // com.wsg.dnd.sdk.AbstractSdk
    public void activityOnDestory(String params) {
        this.sdk.end();
        LocalBroadcastManager.getInstance(activity).unregisterReceiver(this.loginReceiver);
    }

    @Override // com.wsg.dnd.sdk.AbstractSdk
    public void downloadSuccess(String params) {
    }

    @Override // com.wsg.dnd.sdk.AbstractSdk
    public void downloadFail(String params) {
    }

    @Override // com.wsg.dnd.sdk.AbstractSdk
    public void findPrice(String params) {
    }

    @Override // com.wsg.dnd.sdk.AbstractSdk
    public void getAreaCode(String params) {
    }

    @Override // com.wsg.dnd.sdk.AbstractSdk
    public void payOk(String params) {
    }

    @Override // com.wsg.dnd.sdk.AbstractSdk
    public void palyerUpgrade(String params) {
    }

    @Override // com.wsg.dnd.sdk.AbstractSdk
    public void bindAccount(String params) {
    }

    @Override // com.wsg.dnd.sdk.AbstractSdk
    public void inviteFriends(String params) {
        Log.i(SELFTAG, "vnFbInviteFriends " + params);
        this.sdk.InviteFacebook(activity, new OnInviteFBListener() { // from class: com.wsg.dnd.sdk.impl.VnSdk.2
            @Override // com.vtcmobile.gamesdk.callback.OnInviteFBListener
            public void onSuccess(String requestId, int numberOfInvitedPpl) {
                Log.i(VnSdk.SELFTAG, "vnFbInviteFriends onSuccess");
                Log.i(VnSdk.SELFTAG, "requestId :" + requestId + " anumberOfInvitedPplrg1:" + numberOfInvitedPpl);
                Cocos2dxHelper.nativeCallCFunc("VN-InvitedFriend|" + numberOfInvitedPpl + "|" + requestId);
            }

            @Override // com.vtcmobile.gamesdk.callback.OnInviteFBListener
            public void onError(String arg0) {
                Log.i(VnSdk.SELFTAG, "vnFbInviteFriends onError");
                Log.i(VnSdk.SELFTAG, "arg0 :" + arg0);
            }
        });
    }

    @Override // com.wsg.dnd.sdk.AbstractSdk
    public void activityOnResult(int requestCode, int resultCode, Intent data) {
        ScoinGameSDK.handleActivityResult(activity, requestCode, resultCode, data, new OnPublishFBFeedListener() { // from class: com.wsg.dnd.sdk.impl.VnSdk.3
            @Override // com.vtcmobile.gamesdk.callback.OnPublishFBFeedListener
            public void onSuccess(String arg0) {
                Log.i(VnSdk.SELFTAG, "OnPublishFBFeedListener onSuccess arg0 : " + arg0);
            }

            @Override // com.vtcmobile.gamesdk.callback.OnPublishFBFeedListener
            public void onError(String arg0) {
                Log.i(VnSdk.SELFTAG, "OnPublishFBFeedListener onError arg0 : " + arg0);
            }
        });
    }

    public static class LoginReceiver extends ScoinReceiver {
        @Override // com.vtcmobile.gamesdk.core.ScoinReceiver
        public void onLoginSuccess(ScoinSession arg0) {
            Log.i(VnSdk.SELFTAG, "onLoginSuccess  ");
            if (VnSdk.DEBUG) {
                Log.i(VnSdk.SELFTAG, "arg0.userId : " + arg0.userId);
                Log.i(VnSdk.SELFTAG, "arg0.accessToken : " + arg0.accessToken);
            }
            Cocos2dxHelper.nativeOnLogin(String.valueOf(arg0.userId) + AbstractSdk.SPLIT_CHAR2 + arg0.accessToken);
            Cocos2dxHelper.nativeCallCFunc("VNSDK-LoginSuccess");
        }

        @Override // com.vtcmobile.gamesdk.core.ScoinReceiver
        public void onLogoutSuccess() {
            Log.i("VnSdk", "onLogoutSuccess  ");
        }

        @Override // com.vtcmobile.gamesdk.core.ScoinReceiver
        public void onPaymentSuccess(ScoinTransResult arg0) {
            Log.i("VnSdk", "onPaymentSuccess  ");
            if (VnSdk.DEBUG) {
                Log.i("VnSdk", "arg0.transId : " + arg0.transId);
                Log.i("VnSdk", "arg0.currency : " + arg0.currency);
                Log.i("VnSdk", "arg0.message : " + arg0.message);
                Log.i("VnSdk", "arg0.partnerInfo : " + arg0.partnerInfo);
                Log.i("VnSdk", "arg0.paymentType : " + arg0.paymentType);
                Log.i("VnSdk", "arg0.amount : " + arg0.amount);
            }
        }
    }
}