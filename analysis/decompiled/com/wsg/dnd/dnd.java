package com.wsg.dnd;

import android.content.Context;
import android.content.Intent;
import android.net.Uri;
import android.net.wifi.WifiInfo;
import android.net.wifi.WifiManager;
import android.os.Bundle;
import android.os.Environment;
import android.util.Log;
import android.view.KeyEvent;
import android.webkit.CookieManager;
import android.webkit.WebView;
import android.webkit.WebViewClient;
import android.widget.LinearLayout;
import com.wsg.dnd.error.ErrorHelper;
import com.wsg.dnd.trackingsdk.AbstractTrackingSdk;
import java.io.File;
import org.cocos2dx.lib.Cocos2dxActivity;
import org.cocos2dx.lib.Cocos2dxGLSurfaceView;
import org.cocos2dx.lib.Cocos2dxHelper;

/* JADX INFO: loaded from: classes.dex */
public class dnd extends Cocos2dxActivity {
    private LinearLayout _webLayout;
    private WebView _webView;
    private static Context sContext = null;
    public static String m_strWriteablePath = new String();

    static {
        System.loadLibrary("cocos2dcpp");
    }

    @Override // org.cocos2dx.lib.Cocos2dxActivity, android.app.Activity
    protected void onCreate(Bundle savedInstanceState) {
        super.onCreate(savedInstanceState);
        sContext = this;
        initWriteablePath();
        this._webLayout = new LinearLayout(this);
        addContentView(this._webLayout, new LinearLayout.LayoutParams(-1, -1));
    }

    @Override // org.cocos2dx.lib.Cocos2dxActivity
    public Cocos2dxGLSurfaceView onCreateView() {
        Cocos2dxGLSurfaceView glSurfaceView = new Cocos2dxGLSurfaceView(this);
        glSurfaceView.setEGLConfigChooser(5, 6, 5, 0, 16, 8);
        return glSurfaceView;
    }

    public static Object GetWriteablePath() {
        File writeableFile = sContext.getFilesDir();
        String writeablePath = writeableFile.getPath();
        return writeablePath;
    }

    public static void initWriteablePath() {
        m_strWriteablePath = (String) GetWriteablePath();
        File filemac = new File(String.valueOf(m_strWriteablePath) + "/cache");
        if (!filemac.exists()) {
            filemac.mkdirs();
        }
    }

    public static Object getMacAddr() {
        WifiManager wifi = (WifiManager) sContext.getSystemService("wifi");
        WifiInfo info = wifi.getConnectionInfo();
        return info.getMacAddress();
    }

    public static void onNativeCrashed(String dumpPath) {
        ErrorHelper.sendErrorToGMServer(dumpPath, new String(getUUID()));
    }

    public static void ASynBrowUrl(String url) {
        Uri uri = Uri.parse(url);
        Intent intent = new Intent("android.intent.action.VIEW", uri);
        sContext.startActivity(intent);
    }

    public static char[] getUUID() {
        boolean useSelfUuidFlag = AndroidHelper.hadSelfUUID();
        if (useSelfUuidFlag) {
            String selfUuid = AndroidHelper.getSelfUUID();
            return selfUuid.toCharArray();
        }
        String newSelfUuid = AndroidHelper.getSelfUUID();
        if (newSelfUuid == null) {
            newSelfUuid = AndroidHelper.getSelfUUID();
        }
        AndroidHelper.saveSelfUUID(newSelfUuid);
        return newSelfUuid.toCharArray();
    }

    public static void playVideo() {
        PlayVideo.SetActivity((dnd) sContext);
        PlayVideo.playVideo("ppyzres/startmv.mp4");
    }

    public static Object getPackName() {
        return sContext.getPackageName();
    }

    public static Object GetExternalFilesDir() {
        return Environment.getExternalStorageDirectory().getAbsolutePath();
    }

    public static Object getDevice() {
        return "";
    }

    public static Object getJavaActivity() {
        return sContext;
    }

    public void updateURL(final String url) {
        runOnUiThread(new Runnable() { // from class: com.wsg.dnd.dnd.1
            @Override // java.lang.Runnable
            public void run() {
                dnd.this._webView.loadUrl(url);
            }
        });
    }

    public void removeWebView() {
        runOnUiThread(new Runnable() { // from class: com.wsg.dnd.dnd.2
            @Override // java.lang.Runnable
            public void run() {
                if (dnd.this._webView != null) {
                    dnd.this._webLayout.removeView(dnd.this._webView);
                    dnd.this._webView.destroy();
                    dnd.this._webView = null;
                }
            }
        });
    }

    @Override // android.app.Activity, android.view.KeyEvent.Callback
    public boolean onKeyDown(int keyCode, KeyEvent event) {
        Log.d("SDKTEST", "onKeyDown");
        if (keyCode == 4 && this._webView != null) {
            return false;
        }
        if (keyCode == 4) {
            Cocos2dxHelper.nativeCallJava("SHOW_EXITGAME_DIALOG", AndroidHelper.EXITGAME_DIALOG_SHOW);
            return false;
        }
        return super.onKeyDown(keyCode, event);
    }

    public void displayWebView(final int x, final int y, final int width, final int height) {
        runOnUiThread(new Runnable() { // from class: com.wsg.dnd.dnd.3
            @Override // java.lang.Runnable
            public void run() {
                dnd.this._webView = new WebView(dnd.sContext);
                dnd.this._webLayout.addView(dnd.this._webView);
                LinearLayout.LayoutParams linearParams = (LinearLayout.LayoutParams) dnd.this._webView.getLayoutParams();
                linearParams.leftMargin = x;
                linearParams.topMargin = y;
                linearParams.width = width;
                linearParams.height = height;
                dnd.this._webView.setLayoutParams(linearParams);
                dnd.this._webView.setBackgroundColor(0);
                dnd.this._webView.setHorizontalScrollBarEnabled(false);
                dnd.this._webView.setVerticalScrollBarEnabled(false);
                dnd.this._webView.getSettings().setCacheMode(2);
                dnd.this._webView.getSettings().setAppCacheEnabled(false);
                dnd.this._webView.getSettings().setJavaScriptEnabled(true);
                CookieManager.getInstance().setAcceptCookie(true);
                dnd.this._webView.setWebViewClient(new WebViewClient() { // from class: com.wsg.dnd.dnd.3.1
                    @Override // android.webkit.WebViewClient
                    public boolean shouldOverrideUrlLoading(WebView view, String url) {
                        return false;
                    }
                });
            }
        });
    }

    public boolean webViewIsVisable() {
        return this._webView != null;
    }

    @Override // org.cocos2dx.lib.Cocos2dxActivity, android.app.Activity
    protected void onPause() {
        super.onPause();
        Cocos2dxHelper.nativeCallJava("sdkOnPause", 8);
        Cocos2dxHelper.nativeCallJava("trackingSdkOnPause", 114);
    }

    @Override // org.cocos2dx.lib.Cocos2dxActivity, android.app.Activity
    protected void onResume() {
        super.onResume();
        Cocos2dxHelper.nativeCallJava("onResume", 9);
        Cocos2dxHelper.nativeCallJava("trackingSdkOnResume", 113);
        if (!PlayVideo.shareInstance().videoViewIsNull() && AndroidHelper.isRemoveVideoView()) {
            PlayVideo.shareInstance().onVideoFinish();
            Cocos2dxHelper.nativeCallCFunc("GOTO_MAIN_SCENE");
        }
    }

    @Override // android.app.Activity
    protected void onStop() {
        Cocos2dxHelper.nativeCallJava("sdkOnStop", 14);
        Cocos2dxHelper.nativeCallJava("sdkOnStop", AbstractTrackingSdk.LOG_ACTIVITY_ONSTOP);
        super.onStop();
    }

    @Override // android.app.Activity
    protected void onStart() {
        super.onStart();
        Cocos2dxHelper.nativeCallJava("sdkOnStart", 18);
        Cocos2dxHelper.nativeCallJava("sdkOnStart", AbstractTrackingSdk.LOG_ACTIVITY_ONSTART);
    }

    @Override // android.app.Activity
    protected void onRestart() {
        super.onRestart();
        Cocos2dxHelper.nativeCallJava("sdkOnRestart", 17);
    }

    @Override // android.app.Activity
    protected void onActivityResult(int requestCode, int resultCode, Intent data) {
        super.onActivityResult(requestCode, resultCode, data);
        Cocos2dxHelper.getSdk().activityOnResult(requestCode, resultCode, data);
    }

    @Override // android.app.Activity
    protected void onDestroy() {
        Cocos2dxHelper.nativeCallJava("sdkOnDestroy", 15);
        super.onDestroy();
    }
}