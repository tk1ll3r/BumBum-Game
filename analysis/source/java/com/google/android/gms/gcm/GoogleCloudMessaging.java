package com.google.android.gms.gcm;

import android.app.PendingIntent;
import android.content.Context;
import android.content.Intent;
import android.content.pm.PackageManager;
import android.os.Bundle;
import android.os.Handler;
import android.os.Looper;
import android.os.Message;
import android.os.Messenger;
import android.util.Log;
import java.io.IOException;
import java.util.Collections;
import java.util.HashMap;
import java.util.Map;
import java.util.concurrent.BlockingQueue;
import java.util.concurrent.LinkedBlockingQueue;
import java.util.concurrent.TimeUnit;
import java.util.concurrent.atomic.AtomicInteger;

/* JADX INFO: loaded from: classes.dex */
public class GoogleCloudMessaging {
    public static final String ERROR_MAIN_THREAD = "MAIN_THREAD";
    public static final String ERROR_SERVICE_NOT_AVAILABLE = "SERVICE_NOT_AVAILABLE";
    public static final String MESSAGE_TYPE_DELETED = "deleted_messages";
    public static final String MESSAGE_TYPE_MESSAGE = "gcm";
    public static final String MESSAGE_TYPE_SEND_ERROR = "send_error";
    public static final String MESSAGE_TYPE_SEND_EVENT = "send_event";
    static GoogleCloudMessaging zzaoR;
    private PendingIntent zzaoS;
    private Context zzmH;
    private static String zzaoN = null;
    public static int zzaoO = 5000000;
    public static int zzaoP = 6500000;
    public static int zzaoQ = 7000000;
    private static final AtomicInteger zzaoU = new AtomicInteger(1);
    private final BlockingQueue<Intent> zzaoV = new LinkedBlockingQueue();
    private Map<String, Handler> zzaoT = Collections.synchronizedMap(new HashMap());
    final Messenger zzaoW = new Messenger(new Handler(Looper.getMainLooper()) { // from class: com.google.android.gms.gcm.GoogleCloudMessaging.1
        @Override // android.os.Handler
        public void handleMessage(Message msg) {
            if (msg == null || !(msg.obj instanceof Intent)) {
                Log.w("GCM", "Dropping invalid message");
            }
            Intent intent = (Intent) msg.obj;
            if ("com.google.android.c2dm.intent.REGISTRATION".equals(intent.getAction())) {
                GoogleCloudMessaging.this.zzaoV.add(intent);
            } else {
                if (GoogleCloudMessaging.this.zzj(intent)) {
                    return;
                }
                intent.setPackage(GoogleCloudMessaging.this.zzmH.getPackageName());
                GoogleCloudMessaging.this.zzmH.sendBroadcast(intent);
            }
        }
    });

    public static synchronized GoogleCloudMessaging getInstance(Context context) {
        if (zzaoR == null) {
            zzaoR = new GoogleCloudMessaging();
            zzaoR.zzmH = context.getApplicationContext();
        }
        return zzaoR;
    }

    private String zza(Intent intent, String str) throws IOException {
        if (intent == null) {
            throw new IOException(ERROR_SERVICE_NOT_AVAILABLE);
        }
        String stringExtra = intent.getStringExtra(str);
        if (stringExtra != null) {
            return stringExtra;
        }
        String stringExtra2 = intent.getStringExtra("error");
        if (stringExtra2 != null) {
            throw new IOException(stringExtra2);
        }
        throw new IOException(ERROR_SERVICE_NOT_AVAILABLE);
    }

    private void zza(String str, String str2, long j, int i, Bundle bundle) throws IOException {
        if (str == null) {
            throw new IllegalArgumentException("Missing 'to'");
        }
        Intent intent = new Intent("com.google.android.gcm.intent.SEND");
        if (bundle != null) {
            intent.putExtras(bundle);
        }
        zzk(intent);
        intent.setPackage(zzae(this.zzmH));
        intent.putExtra("google.to", str);
        intent.putExtra("google.message_id", str2);
        intent.putExtra("google.ttl", Long.toString(j));
        intent.putExtra("google.delay", Integer.toString(i));
        this.zzmH.sendOrderedBroadcast(intent, "com.google.android.gtalkservice.permission.GTALK_SERVICE");
    }

    public static String zzae(Context context) {
        if (zzaoN == null) {
            zzaoN = "com.google.android.gms";
        }
        return zzaoN;
    }

    public static int zzaf(Context context) {
        try {
            return context.getPackageManager().getPackageInfo(zzae(context), 0).versionCode;
        } catch (PackageManager.NameNotFoundException e) {
            return -1;
        }
    }

    /* JADX INFO: Access modifiers changed from: private */
    public boolean zzj(Intent intent) {
        Handler handlerRemove;
        String stringExtra = intent.getStringExtra("In-Reply-To");
        if (stringExtra == null && intent.hasExtra("error")) {
            stringExtra = intent.getStringExtra("google.message_id");
        }
        if (stringExtra == null || (handlerRemove = this.zzaoT.remove(stringExtra)) == null) {
            return false;
        }
        Message messageObtain = Message.obtain();
        messageObtain.obj = intent;
        return handlerRemove.sendMessage(messageObtain);
    }

    private Intent zzs(Bundle bundle) throws IOException {
        if (Looper.getMainLooper() == Looper.myLooper()) {
            throw new IOException(ERROR_MAIN_THREAD);
        }
        if (zzaf(this.zzmH) < 0) {
            throw new IOException("Google Play Services missing");
        }
        if (bundle == null) {
            bundle = new Bundle();
        }
        Intent intent = new Intent("com.google.android.c2dm.intent.REGISTER");
        intent.setPackage(zzae(this.zzmH));
        zzk(intent);
        intent.putExtra("google.message_id", zzsn());
        intent.putExtras(bundle);
        intent.putExtra("google.messenger", this.zzaoW);
        this.zzmH.startService(intent);
        try {
            return this.zzaoV.poll(30000L, TimeUnit.MILLISECONDS);
        } catch (InterruptedException e) {
            throw new IOException(e.getMessage());
        }
    }

    private String zzsn() {
        return "google.rpc" + String.valueOf(zzaoU.getAndIncrement());
    }

    public void close() {
        zzso();
    }

    public String getMessageType(Intent intent) {
        if (!"com.google.android.c2dm.intent.RECEIVE".equals(intent.getAction())) {
            return null;
        }
        String stringExtra = intent.getStringExtra("message_type");
        return stringExtra == null ? MESSAGE_TYPE_MESSAGE : stringExtra;
    }

    public synchronized String register(String... senderIds) throws IOException {
        Bundle bundle;
        String strZzc = zzc(senderIds);
        bundle = new Bundle();
        bundle.putString("sender", strZzc);
        return zza(zzs(bundle), "registration_id");
    }

    public void send(String to, String msgId, long timeToLive, Bundle data) throws IOException {
        zza(to, msgId, timeToLive, -1, data);
    }

    public void send(String to, String msgId, Bundle data) throws IOException {
        send(to, msgId, -1L, data);
    }

    public synchronized void unregister() throws IOException {
        if (Looper.getMainLooper() == Looper.myLooper()) {
            throw new IOException(ERROR_MAIN_THREAD);
        }
        Intent intent = new Intent("com.google.android.c2dm.intent.UNREGISTER");
        intent.setPackage(zzae(this.zzmH));
        intent.putExtra("google.messenger", this.zzaoW);
        zzk(intent);
        this.zzmH.startService(intent);
        try {
            zza(this.zzaoV.poll(30000L, TimeUnit.MILLISECONDS), "unregistered");
        } catch (InterruptedException e) {
            throw new IOException(e.getMessage());
        }
    }

    String zzc(String... strArr) {
        if (strArr == null || strArr.length == 0) {
            throw new IllegalArgumentException("No senderIds");
        }
        StringBuilder sb = new StringBuilder(strArr[0]);
        for (int i = 1; i < strArr.length; i++) {
            sb.append(',').append(strArr[i]);
        }
        return sb.toString();
    }

    synchronized void zzk(Intent intent) {
        if (this.zzaoS == null) {
            Intent intent2 = new Intent();
            intent2.setPackage("com.google.example.invalidpackage");
            this.zzaoS = PendingIntent.getBroadcast(this.zzmH, 0, intent2, 0);
        }
        intent.putExtra("app", this.zzaoS);
    }

    synchronized void zzso() {
        if (this.zzaoS != null) {
            this.zzaoS.cancel();
            this.zzaoS = null;
        }
    }
}