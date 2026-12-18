package com.wsg.dnd;

import android.app.Activity;
import android.content.ActivityNotFoundException;
import android.content.Context;
import android.content.Intent;
import android.net.Uri;
import android.os.Build;
import android.os.Bundle;
import android.util.Log;
import android.widget.Toast;
import java.io.BufferedReader;
import java.io.File;
import java.io.IOException;
import java.io.InputStream;
import java.io.InputStreamReader;
import java.text.MessageFormat;

/* JADX INFO: loaded from: classes.dex */
public class CrashHandler extends Activity {
    @Override // android.app.Activity
    protected void onCreate(Bundle savedInstanceState) {
        super.onCreate(savedInstanceState);
        String dumpPath = getIntent().getStringExtra("dumpPath");
        Log.d("CRASHTEST", "onCreate");
        try {
            Process process = Runtime.getRuntime().exec(new String[]{"logcat", "-d", "-v", "threadtime"});
            String log = readAllOf(process.getInputStream());
            tryEmailAuthor(this, true, log, dumpPath);
            sendErrorToGMServer(dumpPath);
            Runtime.getRuntime().exec(new String[]{"logcat", "-c"});
        } catch (IOException e) {
            e.printStackTrace();
            Toast.makeText(this, e.toString(), 1).show();
        }
    }

    private void sendErrorToGMServer(String filePath) {
        Log.d("CRASHTEST", "sendErrorToGMServer");
        File file = new File(filePath);
        if (file.exists()) {
            Log.d("CRASHTEST", "error file exist");
        } else {
            Log.d("CRASHTEST", "error file not exist");
        }
    }

    private void restartApplication() {
        Intent intent = getPackageManager().getLaunchIntentForPackage(getPackageName());
        intent.addFlags(67108864);
        startActivity(intent);
    }

    static boolean tryEmailAuthor(Context c, boolean isCrash, String body, String dumpPath) {
        Intent i = new Intent("android.intent.action.SEND");
        String modVer = "";
        try {
            Process p = Runtime.getRuntime().exec(new String[]{"getprop", "ro.modversion"});
            modVer = readAllOf(p.getInputStream()).trim();
        } catch (Exception e) {
        }
        if (modVer.length() == 0) {
            modVer = "original";
        }
        i.putExtra("android.intent.extra.EMAIL", new String[]{"350661435@qq.com", ""});
        i.putExtra("android.intent.extra.SUBJECT", MessageFormat.format("Crash: ppyz v{0} on {1} / {2} / {3}", getVersion(c), Build.MODEL, modVer, Build.FINGERPRINT));
        i.setType("message/rfc822");
        if (body == null) {
            body = "";
        }
        i.putExtra("android.intent.extra.TEXT", body);
        i.putExtra("android.intent.extra.STREAM", Uri.parse("file://" + dumpPath));
        try {
            c.startActivity(i);
            return true;
        } catch (ActivityNotFoundException e2) {
            try {
                c.startActivity(Intent.createChooser(i, null));
            } catch (Exception e3) {
                e3.printStackTrace();
                Toast.makeText(c, e3.toString(), 1).show();
            }
            return false;
        }
    }

    static String getVersion(Context c) {
        try {
            return c.getPackageManager().getPackageInfo(c.getPackageName(), 0).versionName;
        } catch (Exception e) {
            return "unknown";
        }
    }

    static String readAllOf(InputStream s) throws IOException {
        BufferedReader bufferedReader = new BufferedReader(new InputStreamReader(s));
        StringBuilder log = new StringBuilder();
        while (true) {
            String line = bufferedReader.readLine();
            if (line != null) {
                log.append(line);
                log.append("\n");
            } else {
                return log.toString();
            }
        }
    }
}