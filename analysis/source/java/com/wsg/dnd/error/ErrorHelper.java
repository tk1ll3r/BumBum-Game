package com.wsg.dnd.error;

import android.os.Build;
import android.util.Log;
import java.io.File;
import java.io.FileInputStream;
import java.io.IOException;
import java.io.UnsupportedEncodingException;
import java.util.ArrayList;
import java.util.List;
import org.apache.http.NameValuePair;
import org.apache.http.client.ClientProtocolException;
import org.apache.http.client.entity.UrlEncodedFormEntity;
import org.apache.http.client.methods.HttpPost;
import org.apache.http.impl.client.DefaultHttpClient;
import org.apache.http.message.BasicNameValuePair;

/* JADX INFO: loaded from: classes.dex */
public class ErrorHelper {
    private static String GMSERVER_API = "http://123.57.12.130:8887/error/androidcollect.action";

    public static void setErrorCollectApi(String api) {
        GMSERVER_API = api;
    }

    public static void sendErrorToGMServer(String filePath, String uuid) {
        File file = new File(filePath);
        if (file.exists()) {
            List<NameValuePair> params = new ArrayList<>();
            HttpPost post = new HttpPost(GMSERVER_API);
            try {
                Long fileLength = Long.valueOf(file.length());
                byte[] errorBytes = new byte[fileLength.intValue()];
                FileInputStream in = new FileInputStream(file);
                in.read(errorBytes);
                in.close();
                String errorStr = new String(CryptionUtil.encrypt64(errorBytes, "ppyzbmw5dc"));
                params.add(new BasicNameValuePair("error", errorStr));
                params.add(new BasicNameValuePair("sys_name", "Android"));
                params.add(new BasicNameValuePair("sys_uuid", uuid));
                params.add(new BasicNameValuePair("sys_version", Build.VERSION.RELEASE));
                params.add(new BasicNameValuePair("dev", Build.MODEL));
                post.setEntity(new UrlEncodedFormEntity(params));
                new DefaultHttpClient().execute(post);
            } catch (UnsupportedEncodingException e) {
                Log.d("CRASHTEST", "UnsupportedEncodingException");
                e.printStackTrace();
            } catch (ClientProtocolException e2) {
                Log.d("CRASHTEST", "ClientProtocolException");
                e2.printStackTrace();
            } catch (IOException e3) {
                Log.d("CRASHTEST", "IOException");
                e3.printStackTrace();
            }
            Log.d("CRASHTEST", "error file exist");
            return;
        }
        Log.d("CRASHTEST", "error file not exist");
    }
}