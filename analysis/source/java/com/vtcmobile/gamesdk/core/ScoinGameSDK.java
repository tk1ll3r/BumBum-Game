package com.vtcmobile.gamesdk.core;

import android.annotation.SuppressLint;
import android.app.Activity;
import android.app.ProgressDialog;
import android.content.Context;
import android.content.Intent;
import android.content.pm.PackageManager;
import android.graphics.drawable.ColorDrawable;
import android.net.Uri;
import android.os.Build;
import android.os.Bundle;
import android.os.Handler;
import android.support.v4.app.ActivityCompat;
import android.text.TextUtils;
import android.util.Log;
import android.view.LayoutInflater;
import android.view.View;
import android.view.ViewGroup;
import android.view.WindowManager;
import android.view.animation.AlphaAnimation;
import android.widget.ImageView;
import android.widget.TextView;
import android.widget.Toast;
import com.android.volley.Response;
import com.appsflyer.AppsFlyerLib;
import com.facebook.CallbackManager;
import com.facebook.FacebookSdk;
import com.facebook.appevents.AppEventsLogger;
import com.facebook.login.LoginManager;
import com.facebook.share.internal.ShareConstants;
import com.facebook.share.model.GameRequestContent;
import com.facebook.share.model.ShareContent;
import com.facebook.share.model.ShareLinkContent;
import com.facebook.share.widget.GameRequestDialog;
import com.facebook.share.widget.ShareDialog;
import com.google.android.gms.gcm.GoogleCloudMessaging;
import com.vtcmobile.gamesdk.AuthenActivity;
import com.vtcmobile.gamesdk.FloatActivity;
import com.vtcmobile.gamesdk.PaymentActivity;
import com.vtcmobile.gamesdk.R;
import com.vtcmobile.gamesdk.UpdatePhoneActivity;
import com.vtcmobile.gamesdk.UserInfoActivity;
import com.vtcmobile.gamesdk.callback.OnGetGameRatingListener;
import com.vtcmobile.gamesdk.callback.OnGetGameReminderListener;
import com.vtcmobile.gamesdk.callback.OnGetGameStateListener;
import com.vtcmobile.gamesdk.callback.OnGetUserBalanceListener;
import com.vtcmobile.gamesdk.callback.OnInviteFBListener;
import com.vtcmobile.gamesdk.callback.OnPublishFBFeedListener;
import com.vtcmobile.gamesdk.callback.OnUploadImageListener;
import com.vtcmobile.gamesdk.callback.TransactionStatusCallback;
import com.vtcmobile.gamesdk.models.QuestModel;
import com.vtcmobile.gamesdk.models.ScoinSession;
import com.vtcmobile.gamesdk.widgets.BadgeView;
import com.vtcmobile.gamesdk.widgets.FloatButton;
import defpackage.ab;
import defpackage.al;
import defpackage.am;
import defpackage.an;
import defpackage.ao;
import defpackage.ap;
import defpackage.aq;
import defpackage.ar;
import defpackage.as;
import defpackage.at;
import defpackage.au;
import defpackage.av;
import defpackage.aw;
import defpackage.ax;
import defpackage.ay;
import defpackage.az;
import defpackage.bb;
import defpackage.bc;
import defpackage.bd;
import defpackage.be;
import defpackage.bf;
import defpackage.bh;
import defpackage.bi;
import defpackage.bj;
import defpackage.bk;
import defpackage.bn;
import defpackage.bo;
import defpackage.bp;
import defpackage.bq;
import defpackage.br;
import defpackage.bs;
import defpackage.bt;
import defpackage.bu;
import defpackage.bv;
import defpackage.bw;
import defpackage.bx;
import defpackage.by;
import defpackage.bz;
import defpackage.ca;
import defpackage.cb;
import defpackage.cc;
import defpackage.d;
import defpackage.ms;
import defpackage.mt;
import defpackage.mu;
import defpackage.mw;
import defpackage.mx;
import defpackage.pp;
import defpackage.qn;
import defpackage.qv;
import defpackage.qx;
import java.text.SimpleDateFormat;
import java.util.ArrayList;
import java.util.Arrays;
import java.util.Date;
import java.util.Locale;

/* JADX INFO: loaded from: classes.dex */
public class ScoinGameSDK implements ab, qv {
    private static ScoinGameSDK a;
    private static CallbackManager w;
    private static QuestModel x;
    private static BadgeView y;
    private static String[] z = {"android.permission.READ_EXTERNAL_STORAGE", "android.permission.WRITE_EXTERNAL_STORAGE"};
    private Activity b;
    private String c;
    private String d;
    private mu e;
    private mw f;
    private ProgressDialog g;
    private View h;
    private al i;
    private mt j;
    private GoogleCloudMessaging l;
    private String m;
    private WindowManager q;
    private FloatButton r;
    private OnPublishFBFeedListener u;
    private cc v;
    private final String k = getClass().getSimpleName();
    private String n = "827172640311";
    private boolean o = true;
    private volatile boolean p = false;
    private int s = 0;
    private String t = "";

    public static /* synthetic */ String f(ScoinGameSDK scoinGameSDK) {
        return null;
    }

    public static /* synthetic */ OnInviteFBListener i(ScoinGameSDK scoinGameSDK) {
        return null;
    }

    public static ScoinGameSDK getInstance() {
        if (a == null) {
            synchronized (ScoinGameSDK.class) {
                if (a == null) {
                    a = new ScoinGameSDK();
                }
            }
        }
        return a;
    }

    public ScoinGameSDK init(Activity activity, boolean z2, String str, String str2) {
        this.b = activity;
        mx.a(activity);
        this.c = str;
        this.d = str2;
        this.f = mw.a().a(activity);
        this.g = new ProgressDialog(this.b);
        this.g.setMessage(this.b.getString(R.string.loading));
        this.g.setCancelable(false);
        this.g.getWindow().setBackgroundDrawable(new ColorDrawable(0));
        this.e = mu.a().a(this.b, str, str2);
        if (verifyStoragePermissions(activity) && verifyStoragePermissions(activity)) {
            b();
        }
        this.f.b(z2);
        this.j = new mt(activity);
        a(this.c);
        b(this.d);
        ms.a(activity.getApplicationContext());
        return this;
    }

    public void onRequestPermissionsResult(int i, String[] strArr, int[] iArr) {
        switch (i) {
            case 1:
                if (iArr.length > 0 && iArr[0] == 0) {
                    b();
                } else {
                    d.a(this.b, "Thông báo", "Xin vui lòng cấp quyền cho ứng dụng", new bj(this));
                }
                break;
        }
    }

    public static boolean verifyStoragePermissions(Activity activity) {
        int iCheckSelfPermission = ActivityCompat.checkSelfPermission(activity, "android.permission.WRITE_EXTERNAL_STORAGE");
        int iCheckSelfPermission2 = ActivityCompat.checkSelfPermission(activity, "android.permission.READ_EXTERNAL_STORAGE");
        if (iCheckSelfPermission == 0 && iCheckSelfPermission2 == 0) {
            return true;
        }
        ActivityCompat.requestPermissions(activity, z, 1);
        return false;
    }

    @SuppressLint({"NewApi"})
    public void addSDKButton() {
        this.q = (WindowManager) this.b.getSystemService("window");
        WindowManager.LayoutParams layoutParams = new WindowManager.LayoutParams(-2, -2, 2, 520, -3);
        layoutParams.gravity = 49;
        layoutParams.gravity = 51;
        layoutParams.x = 0;
        layoutParams.y = 150;
        this.r = new FloatButton(this.b, this.q, layoutParams);
        this.r.setOnChatheadClickListener(this);
        this.q.addView(this.r, layoutParams);
    }

    public FloatButton getFloatButton() {
        return this.r;
    }

    public void addSDKButton(Context context) {
        this.q = (WindowManager) this.b.getSystemService("window");
        WindowManager.LayoutParams layoutParams = new WindowManager.LayoutParams(-2, -2, 2, 8, -3);
        layoutParams.gravity = 49;
        layoutParams.gravity = 51;
        this.r = new FloatButton(context, this.q, layoutParams);
        this.r.setOnChatheadClickListener(this);
        this.q.addView(this.r, layoutParams);
        this.r.a();
        ImageView imageView = this.r.a;
        imageView.setBackgroundResource(R.drawable.circular);
        imageView.setImageResource(R.drawable.ic_floatbt);
        int iA = pp.a(this.b, 4);
        imageView.setPadding(iA, iA, iA, iA);
        imageView.setScaleType(ImageView.ScaleType.FIT_XY);
        if (Build.VERSION.SDK_INT < 11) {
            AlphaAnimation alphaAnimation = new AlphaAnimation(0.5f, 0.5f);
            alphaAnimation.setDuration(0L);
            alphaAnimation.setFillAfter(true);
            imageView.startAnimation(alphaAnimation);
            return;
        }
        imageView.setAlpha(imageView.getAlpha() / 2.0f);
    }

    public void setAutoLogin(boolean z2) {
        this.o = z2;
        this.f.d(z2);
    }

    /* JADX INFO: Access modifiers changed from: private */
    public void a(String str) {
        this.f.b(str);
    }

    /* JADX INFO: Access modifiers changed from: private */
    public void b(String str) {
        this.f.c(str);
    }

    public void manualLogin() {
        c();
    }

    public void getGameRating(OnGetGameRatingListener onGetGameRatingListener) {
        this.e.a(new bu(this, onGetGameRatingListener), new bx(this, onGetGameRatingListener));
    }

    public void getReminder(OnGetGameReminderListener onGetGameReminderListener) {
        this.e.a(new by(this, onGetGameReminderListener), new bz(this, onGetGameReminderListener));
    }

    public void showUserInfo() {
        if (this.i != null && TextUtils.equals("InReview", this.i.e) && !this.b.isFinishing()) {
            Toast.makeText(this.b, "Account successfully verified !", 0).show();
        } else {
            this.b.startActivity(new Intent(this.b, (Class<?>) UserInfoActivity.class));
        }
    }

    public void makePayment(String str) {
        String strK = this.f.k();
        this.f.g(str);
        if (TextUtils.isEmpty(strK)) {
            Intent intent = new Intent(this.b, (Class<?>) AuthenActivity.class);
            Bundle bundle = new Bundle();
            if (this.i.b != null) {
                bundle.putStringArrayList("com.vtcmobile.gamesdk.login.methods", (ArrayList) this.i.b);
            }
            if (this.i != null && !TextUtils.isEmpty(this.i.e)) {
                bundle.putString("com.vtcmobile.gamesdk.app.status", this.i.e);
            }
            intent.putExtras(bundle);
            this.b.startActivity(intent);
            return;
        }
        Intent intent2 = new Intent(this.b, (Class<?>) PaymentActivity.class);
        Bundle bundle2 = new Bundle();
        bundle2.putString("com.vtcmobile.gamesdk.partner.info", str);
        intent2.putExtras(bundle2);
        this.b.startActivity(intent2);
    }

    public void getUserBalance(OnGetUserBalanceListener onGetUserBalanceListener) {
        String strK = this.f.k();
        if (TextUtils.isEmpty(strK)) {
            Intent intent = new Intent(this.b, (Class<?>) AuthenActivity.class);
            Bundle bundle = new Bundle();
            bundle.putStringArrayList("com.vtcmobile.gamesdk.login.methods", (ArrayList) this.i.b);
            if (!TextUtils.isEmpty(this.i.e)) {
                bundle.putString("com.vtcmobile.gamesdk.app.status", this.i.e);
            }
            intent.putExtras(bundle);
            this.b.startActivity(intent);
            return;
        }
        this.e.b(this.k, strK, new ca(this, onGetUserBalanceListener), new cb(this, onGetUserBalanceListener));
    }

    public void doScoinPayment(String str, String str2, TransactionStatusCallback transactionStatusCallback) {
        String strK = this.f.k();
        if (TextUtils.isEmpty(strK)) {
            Intent intent = new Intent(this.b, (Class<?>) AuthenActivity.class);
            Bundle bundle = new Bundle();
            bundle.putStringArrayList("com.vtcmobile.gamesdk.login.methods", (ArrayList) this.i.b);
            if (this.i != null && !TextUtils.isEmpty(this.i.e)) {
                bundle.putString("com.vtcmobile.gamesdk.app.status", this.i.e);
            }
            intent.putExtras(bundle);
            this.b.startActivity(intent);
            return;
        }
        this.e.c(this.k, strK, str, str2, new an(this, transactionStatusCallback), new ao(this, transactionStatusCallback));
    }

    public void InviteFacebook(Context context, OnInviteFBListener onInviteFBListener) {
        w = CallbackManager.Factory.create();
        LoginManager.getInstance().logOut();
        LoginManager.getInstance().registerCallback(w, new ap(this, context));
        LoginManager.getInstance().logInWithReadPermissions((Activity) context, Arrays.asList("public_profile", "email"));
    }

    public void publishFacebookFeed(String str, String str2, String str3, String str4, Context context, OnPublishFBFeedListener onPublishFBFeedListener) {
        Toast.makeText(this.b, "Temporary Unavailable", 0).show();
        this.u = onPublishFBFeedListener;
        this.v = new cc(this, context);
        this.v.a = "SHARE";
        QuestModel questModel = new QuestModel();
        x = questModel;
        questModel.name = str;
        x.description = str2;
        x.thumb = str3;
        x.urlContent = str4;
        try {
            w = CallbackManager.Factory.create();
            ShareDialog shareDialog = new ShareDialog((Activity) context);
            shareDialog.registerCallback(w, new av(this));
            if (ShareDialog.canShow((Class<? extends ShareContent>) ShareLinkContent.class)) {
                if ((str3.contains("http") || str3.contains("https")) && (str4.contains("http") || str4.contains("https"))) {
                    shareDialog.show(new ShareLinkContent.Builder().setContentTitle(str).setImageUrl(Uri.parse(str3)).setContentDescription(str2).setContentUrl(Uri.parse(str4)).build());
                } else if (str3.contains("http") && str3.contains("https")) {
                    shareDialog.show(new ShareLinkContent.Builder().setContentTitle(str).setImageUrl(Uri.parse(str3)).setContentDescription(str2).build());
                } else {
                    shareDialog.show(new ShareLinkContent.Builder().setContentTitle(str).setContentDescription(str2).setContentUrl(Uri.parse(str4)).build());
                }
            }
        } catch (Exception e) {
            Log.e(this.k, String.valueOf(e));
        }
    }

    public static void handleActivityResult(Activity activity, int i, int i2, Intent intent, OnPublishFBFeedListener onPublishFBFeedListener) {
        try {
            w.onActivityResult(i, i2, intent);
        } catch (Exception e) {
        }
    }

    /* JADX INFO: Access modifiers changed from: private */
    public void b() {
        try {
            if (!this.b.isFinishing() && this.g != null) {
                this.g.show();
                this.h = ((LayoutInflater) this.b.getSystemService("layout_inflater")).inflate(R.layout.progress_dialog_with_bg, (ViewGroup) null);
                ((TextView) this.h.findViewById(R.id.progress_dialog_msg)).setText(this.b.getString(R.string.loading));
                this.g.setContentView(this.h);
            }
            this.e.a(new aw(this), new ay(this));
        } catch (Exception e) {
            e.printStackTrace();
        }
    }

    public void logout(boolean z2) {
        String strD = this.f.d();
        if (!TextUtils.isEmpty(strD)) {
            LoginManager.getInstance().logOut();
            this.e.b(strD, new bh(this, this.b, z2), new bi(this));
        }
    }

    public void trackFBInstall(Context context) {
        try {
            Bundle bundle = context.getPackageManager().getApplicationInfo(context.getPackageName(), 128).metaData;
            if (bundle != null) {
                String string = bundle.getString(FacebookSdk.APPLICATION_ID_PROPERTY);
                Log.e("trackFBInstall", "fb" + string);
                FacebookSdk.sdkInitialize(context.getApplicationContext());
                AppEventsLogger.activateApp(context, string);
            }
        } catch (PackageManager.NameNotFoundException e) {
            Log.e(this.k, "Cant load meta-data, NameNotFound: " + e.getMessage());
        } catch (NullPointerException e2) {
            Log.e(this.k, "Cant to load meta-data, NullPointer: " + e2.getMessage());
        }
    }

    public void trackAppFlyerInstall(Context context) {
        String string;
        try {
            Bundle bundle = context.getPackageManager().getApplicationInfo(context.getPackageName(), 128).metaData;
            if (bundle != null && (string = bundle.getString("appflyer.key")) != null && !TextUtils.isEmpty(string)) {
                AppsFlyerLib.setAppsFlyerKey(string);
                AppsFlyerLib.sendTracking(context.getApplicationContext());
                AppsFlyerLib.setCollectIMEI(false);
            }
        } catch (PackageManager.NameNotFoundException e) {
            Log.e(this.k, "Cant load meta-data, NameNotFound: " + e.getMessage());
        } catch (NullPointerException e2) {
            Log.e(this.k, "Cant to load meta-data, NullPointer: " + e2.getMessage());
        }
    }

    /* JADX INFO: Access modifiers changed from: private */
    public void c() {
        try {
            if (this.i != null) {
                this.e.b(d(), e());
            }
        } catch (Exception e) {
            if (!this.b.isFinishing()) {
                this.g = new ProgressDialog(this.b);
                this.g.setMessage(this.b.getString(R.string.loading));
                this.g.show();
            }
            this.e.b(d(), e());
        }
    }

    private Response.Listener d() {
        return new az(this);
    }

    private Response.ErrorListener e() {
        return new bb(this);
    }

    /* JADX INFO: Access modifiers changed from: private */
    public boolean f() {
        Date date = new Date();
        SimpleDateFormat simpleDateFormat = new SimpleDateFormat("dd-MM-yyyy", Locale.getDefault());
        String str = simpleDateFormat.format(date);
        String strE = this.f.e(str);
        boolean zI = this.f.i();
        if (this.f.j()) {
            return false;
        }
        try {
            if (date.compareTo(simpleDateFormat.parse(strE)) < 0 || zI) {
                return false;
            }
            this.f.c(true);
            this.f.d(str);
            return true;
        } catch (Exception e) {
            return false;
        }
    }

    public void showWelcomMessage(ScoinSession scoinSession, Activity activity) {
        if (scoinSession != null) {
            View viewInflate = ((LayoutInflater) activity.getSystemService("layout_inflater")).inflate(R.layout.login_msg, (ViewGroup) null);
            ((TextView) viewInflate.findViewById(R.id.message)).setText(String.format(activity.getString(R.string.welcome_back_msg), scoinSession.userName));
            qn qnVar = new qn(activity, viewInflate);
            qx qxVarA = qx.a();
            qxVarA.a.add(qnVar);
            qxVarA.b();
        }
    }

    @Override // defpackage.ab
    public void onDownloadComplete(String str) {
        pp.a(this.b, str);
        if (this.r != null && this.q != null) {
            try {
                this.q.removeView(this.r);
            } catch (Exception e) {
            }
            this.r = null;
            this.q = null;
        }
        this.b.finish();
    }

    @Override // defpackage.ab
    public void onDownloadError() {
        d.a(this.b, "Lỗi tải bản cập nhật");
    }

    @Override // defpackage.qv
    public void onTouch(FloatButton floatButton) {
    }

    @Override // defpackage.qv
    public void onDragging(FloatButton floatButton) {
    }

    @Override // defpackage.qv
    public void onStopDrag(FloatButton floatButton) {
    }

    public void onDestoryView(FloatButton floatButton) {
    }

    public void end() {
        if (this.r != null && this.q != null) {
            try {
                this.q.removeView(this.r);
            } catch (Exception e) {
            }
            this.r = null;
            this.q = null;
        }
    }

    public String getAvatarLink() {
        if (this.f == null || this.e == null) {
            return "";
        }
        return mu.a(this.f.d());
    }

    public void uploadImage(String str, OnUploadImageListener onUploadImageListener) {
        if (this.f != null && this.e != null) {
            this.e.n(this.f.k(), str, new bs(this, onUploadImageListener), new bt(this, onUploadImageListener));
        } else {
            Toast.makeText(this.b, this.b.getString(R.string.invalid_session), 0).show();
        }
    }

    public void getGameState(OnGetGameStateListener onGetGameStateListener) {
        if (this.f != null && this.e != null) {
            this.e.a(new bv(this, onGetGameStateListener), new bw(this, onGetGameStateListener));
        } else {
            Toast.makeText(this.b, this.b.getString(R.string.invalid_session), 0).show();
        }
    }

    @Override // defpackage.qv
    public void onClick(FloatButton floatButton) {
        String strK = this.f.k();
        ms.a("FLOAT_BUTTON", "CLICK", "");
        if (TextUtils.isEmpty(strK)) {
            this.e.b(d(), e());
        } else {
            this.b.startActivity(new Intent(this.b, (Class<?>) FloatActivity.class));
        }
    }

    public static /* synthetic */ Response.Listener a(ScoinGameSDK scoinGameSDK, Context context) {
        return new aq(scoinGameSDK, context);
    }

    public static /* synthetic */ Response.ErrorListener b(ScoinGameSDK scoinGameSDK, Context context) {
        return new ar(scoinGameSDK, context);
    }

    public static /* synthetic */ void a(ScoinGameSDK scoinGameSDK, Context context, String str, Bundle bundle, OnInviteFBListener onInviteFBListener) {
        try {
            GameRequestContent gameRequestContentBuild = new GameRequestContent.Builder().setMessage("Mời bạn chơi game").setExclusion(bundle.getString(ShareConstants.WEB_DIALOG_PARAM_EXCLUSIONS)).setMaxRecipents(bundle.getInt(ShareConstants.WEB_DIALOG_PARAM_MAX_RECIPIENTS)).build();
            GameRequestDialog gameRequestDialog = new GameRequestDialog((Activity) context);
            if (gameRequestDialog.canShow(gameRequestContentBuild)) {
                gameRequestDialog.show(gameRequestContentBuild);
                gameRequestDialog.registerCallback(w, new au(scoinGameSDK, onInviteFBListener));
            }
        } catch (Exception e) {
            Log.e(scoinGameSDK.k, String.valueOf(e));
        }
    }

    public static /* synthetic */ Response.Listener j(ScoinGameSDK scoinGameSDK) {
        return new as(scoinGameSDK);
    }

    public static /* synthetic */ Response.ErrorListener k(ScoinGameSDK scoinGameSDK) {
        return new at(scoinGameSDK);
    }

    public static /* synthetic */ void a(ScoinGameSDK scoinGameSDK, boolean z2) {
        scoinGameSDK.p = z2;
        if (scoinGameSDK.p) {
            if (scoinGameSDK.r != null && scoinGameSDK.q != null) {
                try {
                    scoinGameSDK.q.removeView(scoinGameSDK.r);
                } catch (Exception e) {
                }
            }
            scoinGameSDK.r = null;
            scoinGameSDK.q = null;
            scoinGameSDK.addSDKButton();
            return;
        }
        if (scoinGameSDK.r == null || scoinGameSDK.q == null) {
            return;
        }
        try {
            scoinGameSDK.q.removeView(scoinGameSDK.r);
        } catch (Exception e2) {
        }
        scoinGameSDK.r = null;
        scoinGameSDK.q = null;
    }

    public static /* synthetic */ Response.Listener o(ScoinGameSDK scoinGameSDK) {
        return new be(scoinGameSDK);
    }

    public static /* synthetic */ Response.ErrorListener p(ScoinGameSDK scoinGameSDK) {
        return new bf(scoinGameSDK);
    }

    public static /* synthetic */ Response.Listener s(ScoinGameSDK scoinGameSDK) {
        return new bq(scoinGameSDK);
    }

    public static /* synthetic */ Response.ErrorListener t(ScoinGameSDK scoinGameSDK) {
        return new br(scoinGameSDK);
    }

    public static /* synthetic */ Response.Listener u(ScoinGameSDK scoinGameSDK) {
        return new am(scoinGameSDK);
    }

    public static /* synthetic */ Response.ErrorListener v(ScoinGameSDK scoinGameSDK) {
        return new ax(scoinGameSDK);
    }

    public static /* synthetic */ Response.Listener w(ScoinGameSDK scoinGameSDK) {
        return new bo(scoinGameSDK);
    }

    public static /* synthetic */ Response.ErrorListener x(ScoinGameSDK scoinGameSDK) {
        return new bp(scoinGameSDK);
    }

    public static /* synthetic */ void a(ScoinGameSDK scoinGameSDK, String str, String str2) {
        String str3;
        if (pp.h(scoinGameSDK.b)) {
            scoinGameSDK.l = GoogleCloudMessaging.getInstance(scoinGameSDK.b);
            Activity activity = scoinGameSDK.b;
            scoinGameSDK.m = scoinGameSDK.f.n();
            if (TextUtils.isEmpty(scoinGameSDK.m)) {
                Log.i(scoinGameSDK.k, "Registration not found.");
                str3 = "";
            } else if (scoinGameSDK.f.o() != pp.c(activity)) {
                Log.i(scoinGameSDK.k, "App version changed.");
                str3 = "";
            } else {
                str3 = scoinGameSDK.m;
            }
            if (!TextUtils.isEmpty(str3)) {
                return;
            }
            new bk(scoinGameSDK).execute(str, str2);
            return;
        }
        Log.i(scoinGameSDK.k, "No valid Google Play Services APK found.");
    }

    public static /* synthetic */ Response.Listener a(ScoinGameSDK scoinGameSDK, ScoinSession scoinSession) {
        return new bc(scoinGameSDK, scoinSession);
    }

    public static /* synthetic */ Response.ErrorListener b(ScoinGameSDK scoinGameSDK, ScoinSession scoinSession) {
        return new bd(scoinGameSDK, scoinSession);
    }

    public static /* synthetic */ void c(ScoinGameSDK scoinGameSDK, ScoinSession scoinSession) {
        Intent intent = new Intent(scoinGameSDK.b, (Class<?>) UpdatePhoneActivity.class);
        Bundle bundle = new Bundle();
        bundle.putParcelable("com.vtcmobile.gamesdk.user", scoinSession);
        intent.putExtras(bundle);
        scoinGameSDK.b.startActivity(intent);
    }

    public static /* synthetic */ void a(ScoinGameSDK scoinGameSDK, Context context, String str) {
        int iC = pp.c(context);
        Log.i(scoinGameSDK.k, "Saving regId on app version " + iC);
        scoinGameSDK.f.b(iC);
        scoinGameSDK.f.h(str);
    }

    public static /* synthetic */ void a(ScoinGameSDK scoinGameSDK, int i, FloatButton floatButton, Context context) {
        if (floatButton == null) {
            return;
        }
        if (y == null) {
            BadgeView badgeView = new BadgeView(context, floatButton.a);
            y = badgeView;
            badgeView.setBadgeBackgroundColor(context.getResources().getColor(R.color.red));
            y.setBadgePosition(2);
        }
        floatButton.setBadgeView(y);
        if (Build.VERSION.SDK_INT < 11) {
            AlphaAnimation alphaAnimation = new AlphaAnimation(0.5f, 0.5f);
            alphaAnimation.setDuration(0L);
            alphaAnimation.setFillAfter(true);
            y.startAnimation(alphaAnimation);
        } else {
            y.setAlpha(y.getAlpha() / 2.0f);
        }
        y.setBadgeMargin(pp.a(context, 5), pp.a(context, 1));
        if (i <= 0) {
            return;
        }
        new Handler().postDelayed(new bn(scoinGameSDK, i), 400L);
    }
}