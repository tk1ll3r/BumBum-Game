package com.appsflyer.cache;

import android.content.Context;
import android.util.Log;
import com.appsflyer.AppsFlyerLib;
import java.io.File;
import java.io.FileOutputStream;
import java.io.FileReader;
import java.io.OutputStreamWriter;
import java.util.ArrayList;
import java.util.List;

/* JADX INFO: loaded from: classes.dex */
public class CacheManager {
    public static final String AF_CACHE_DIR = "AFRequestCache";
    public static final int CACHE_MAX_SIZE = 20;
    private static CacheManager ourInstance = new CacheManager();

    public static CacheManager getInstance() {
        return ourInstance;
    }

    private CacheManager() {
    }

    private File getCacheDir(Context context) {
        return new File(context.getFilesDir(), AF_CACHE_DIR);
    }

    public void init(Context context) {
        try {
            if (!getCacheDir(context).exists()) {
                getCacheDir(context).mkdir();
            }
        } catch (Exception e) {
            Log.i(AppsFlyerLib.LOG_TAG, "Could not create cache directory");
        }
    }

    public void cacheRequest(RequestCacheData data, Context context) {
        try {
            File cacheDir = getCacheDir(context);
            if (!cacheDir.exists()) {
                cacheDir.mkdir();
            } else if (cacheDir.listFiles().length > 20) {
                Log.i(AppsFlyerLib.LOG_TAG, "reached cache limit, not caching request");
            } else {
                Log.i(AppsFlyerLib.LOG_TAG, "caching request...");
                File requestFile = new File(getCacheDir(context), Long.toString(System.currentTimeMillis()));
                requestFile.createNewFile();
                OutputStreamWriter out = new OutputStreamWriter(new FileOutputStream(requestFile.getPath(), true));
                out.write("version=");
                out.write(data.getVersion());
                out.write(10);
                out.write("url=");
                out.write(data.getRequestURL());
                out.write(10);
                out.write("data=");
                out.write(data.getPostData());
                out.write(10);
                out.flush();
                out.close();
            }
        } catch (Exception e) {
            Log.i(AppsFlyerLib.LOG_TAG, "Could not cache request");
        }
    }

    public List<RequestCacheData> getCachedRequests(Context context) {
        List<RequestCacheData> requests = new ArrayList<>();
        try {
            File cacheDir = getCacheDir(context);
            if (!cacheDir.exists()) {
                cacheDir.mkdir();
            } else {
                File[] files = cacheDir.listFiles();
                for (File file : files) {
                    Log.i(AppsFlyerLib.LOG_TAG, "Found cached request" + file.getName());
                    requests.add(loadRequestData(file));
                }
            }
        } catch (Exception e) {
            Log.i(AppsFlyerLib.LOG_TAG, "Could not cache request");
        }
        return requests;
    }

    private RequestCacheData loadRequestData(File file) {
        try {
            FileReader reader = new FileReader(file);
            char[] chars = new char[(int) file.length()];
            reader.read(chars);
            RequestCacheData cacheData = new RequestCacheData(chars);
            cacheData.setCacheKey(file.getName());
            reader.close();
            return cacheData;
        } catch (Exception e) {
            return null;
        }
    }

    public void deleteRequest(String cacheKey, Context context) {
        File cacheDir = getCacheDir(context);
        File cachedRequestFile = new File(cacheDir, cacheKey);
        Log.i(AppsFlyerLib.LOG_TAG, "Deleting " + cacheKey + " from cache");
        if (cachedRequestFile.exists()) {
            try {
                cachedRequestFile.delete();
            } catch (Exception e) {
                Log.i(AppsFlyerLib.LOG_TAG, "Could not delete " + cacheKey + " from cache", e);
            }
        }
    }
}