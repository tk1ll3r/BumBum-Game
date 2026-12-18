package com.wsg.dnd;

import android.app.Activity;
import android.content.Context;
import android.os.Build;
import android.os.Process;
import android.util.Log;
import com.wsg.dnd.error.ErrorHelper;
import java.io.File;
import java.io.PrintWriter;
import java.io.StringWriter;
import java.util.UUID;
import org.cocos2dx.lib.Cocos2dxHelper;

/* JADX INFO: loaded from: classes.dex */
public class AndroidHelper {
    public static final int DELETE_OLD_RESOURCE = 10003;
    public static final int EXITGAME = 10001;
    public static final int EXITGAME_DIALOG_CANCEL = 10002;
    public static final int EXITGAME_DIALOG_SHOW = 10000;
    public static final int REMOVE_PLAYEFFECT_CHECK = 10007;
    public static final int SET_ERROR_COLLECT_API = 10005;
    public static final int SET_REMOVE_VIDEO_ON_RESUME = 10006;
    public static final int SHOW_LOG = 10004;
    private Activity activity;
    private Context context;
    private boolean isOpenExitDialog = false;
    private static boolean removeVideoView = true;
    private static String SELF_UUID_KEY = "SELF_UUID_KEY";
    private static boolean callExitDialog = false;
    private static boolean setPrices = false;
    private static String shopPrices = null;
    private static boolean buySuccess = false;
    private static String buySuccessResult = null;
    private static boolean removePlayEffectCheck = false;

    public void setContext(Context context) {
        this.context = context;
        this.activity = (Activity) this.context;
        this.activity.getWindow().setFlags(128, 128);
        Cocos2dxHelper.setStringForKey("sys_version", Build.VERSION.RELEASE);
    }

    public static void callLuaBuySuccess(String buySuccessResult2) {
        buySuccessResult = null;
        if (buySuccessResult2 != null) {
            buySuccessResult = buySuccessResult2;
            buySuccess = true;
        }
    }

    public static void runBuySuccessToLua() {
        if (buySuccessResult != null && buySuccess) {
            Log.d("QUE", "AndroidHelper.runBuySuccessToLua()");
            Cocos2dxHelper.nativeCallCFunc("buyingSuccess|" + buySuccessResult);
            buySuccess = false;
        }
    }

    public static void callLuaToSetPrices(String shopPrices2) {
        shopPrices = null;
        if (shopPrices2 != null) {
            shopPrices = shopPrices2;
            setPrices = true;
        }
    }

    public static void runSetPricesToLua() {
        if (shopPrices != null && setPrices) {
            Log.d("QUE", "AndroidHelper.runSetPricesToLua()");
            Cocos2dxHelper.nativeCallCFunc("getPriceSuccess|" + shopPrices);
            setPrices = false;
        }
    }

    public void showExitGameDialog() {
        boolean isWebViewOpen = ((dnd) this.activity).webViewIsVisable();
        if (!isWebViewOpen && !this.isOpenExitDialog) {
            this.isOpenExitDialog = true;
            callExitDialog = true;
        }
    }

    public void exitGame() {
        this.activity.finish();
        Process.killProcess(Process.myPid());
    }

    public void exitGameDialogCancel() {
        Log.d("SDKTEST", "exitGameDialogCancel");
        this.isOpenExitDialog = false;
    }

    public void showLog(String params) {
        Log.d("SHOW_LOG", params);
    }

    public void deleteOldResource(String params) {
        Log.d("SHOW_LOG", "deleteOldResource path : " + params);
        File file = new File(params);
        if (file.exists()) {
            Log.d("SHOW_LOG", "deleteOldResource file Exist ! ");
            boolean flag = delete(file);
            if (flag) {
                Log.d("SHOW_LOG", "deleteOldResource file delete success  ! ");
                return;
            } else {
                Log.d("SHOW_LOG", "deleteOldResource file delete fail  ! ");
                return;
            }
        }
        Log.d("SHOW_LOG", "deleteOldResource file not Exist ! ");
    }

    private boolean delete(File file) {
        if (file == null || !file.exists()) {
            return false;
        }
        if (file.isDirectory()) {
            File[] childFiles = file.listFiles();
            for (File childFile : childFiles) {
                if (childFile.isFile()) {
                    childFile.delete();
                } else if (childFile.isDirectory()) {
                    delete(childFile);
                }
            }
        }
        return file.delete();
    }

    public void callFun(int type, String params) {
        Log.d("SDKTEST", "AndroidHelper type = " + type);
        switch (type) {
            case EXITGAME_DIALOG_SHOW /* 10000 */:
                showExitGameDialog();
                break;
            case EXITGAME /* 10001 */:
                exitGame();
                break;
            case EXITGAME_DIALOG_CANCEL /* 10002 */:
                exitGameDialogCancel();
                break;
            case DELETE_OLD_RESOURCE /* 10003 */:
                deleteOldResource(params);
                break;
            case SHOW_LOG /* 10004 */:
                showLog(params);
                break;
            case SET_ERROR_COLLECT_API /* 10005 */:
                ErrorHelper.setErrorCollectApi(params);
                break;
            case SET_REMOVE_VIDEO_ON_RESUME /* 10006 */:
                if (params.trim().equals("NOT_REMOVE")) {
                    removeVideoView = false;
                }
                break;
            case REMOVE_PLAYEFFECT_CHECK /* 10007 */:
                if (params.trim().equals("REMOVE_PLAYEFFECT_CHECK")) {
                    removePlayEffectCheck = true;
                }
                break;
        }
    }

    public static boolean isCallExitDialog() {
        return callExitDialog;
    }

    public static void setCallExitDialog(boolean callExitDialog2) {
        callExitDialog = callExitDialog2;
    }

    public static boolean isRemoveVideoView() {
        return removeVideoView;
    }

    public static String showError(Exception e) {
        try {
            StringWriter sw = new StringWriter();
            PrintWriter pw = new PrintWriter(sw);
            e.printStackTrace(pw);
            return sw.toString();
        } catch (Exception e2) {
            return "bad getErrorInfoFromException";
        }
    }

    public static boolean isRemovePlayEffectCheck() {
        return removePlayEffectCheck;
    }

    public static String getSelfUUID() {
        String uuid = Cocos2dxHelper.getStringForKey(SELF_UUID_KEY, "");
        if (uuid == null || uuid.trim().equals("")) {
            String uuid2 = String.valueOf(UUID.randomUUID().toString().trim()) + "java";
            Cocos2dxHelper.setStringForKey(SELF_UUID_KEY, uuid2);
            return uuid2;
        }
        return uuid;
    }

    public static void saveSelfUUID(String uuid) {
        Cocos2dxHelper.setStringForKey(SELF_UUID_KEY, uuid);
    }

    public static boolean hadSelfUUID() {
        String javaUuid = Cocos2dxHelper.getStringForKey(SELF_UUID_KEY, "");
        return (javaUuid == null || javaUuid.trim().equals("")) ? false : true;
    }
}