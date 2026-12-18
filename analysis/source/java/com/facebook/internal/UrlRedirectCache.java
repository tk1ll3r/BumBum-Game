package com.facebook.internal;

import android.net.Uri;
import com.facebook.LoggingBehavior;
import java.io.IOException;
import java.io.InputStream;
import java.io.InputStreamReader;
import java.io.OutputStream;

/* JADX INFO: loaded from: classes.dex */
class UrlRedirectCache {
    private static volatile FileLruCache urlRedirectCache;
    static final String TAG = UrlRedirectCache.class.getSimpleName();
    private static final String REDIRECT_CONTENT_TAG = String.valueOf(TAG) + "_Redirect";

    UrlRedirectCache() {
    }

    static synchronized FileLruCache getCache() throws IOException {
        if (urlRedirectCache == null) {
            urlRedirectCache = new FileLruCache(TAG, new FileLruCache.Limits());
        }
        return urlRedirectCache;
    }

    static Uri getRedirectedUri(Uri uri) throws Throwable {
        Uri uri2 = null;
        if (uri != null) {
            String uriString = uri.toString();
            InputStreamReader reader = null;
            try {
                FileLruCache cache = getCache();
                boolean redirectExists = false;
                InputStreamReader reader2 = null;
                while (true) {
                    try {
                        InputStream stream = cache.get(uriString, REDIRECT_CONTENT_TAG);
                        if (stream == null) {
                            break;
                        }
                        redirectExists = true;
                        reader = new InputStreamReader(stream);
                        char[] buffer = new char[128];
                        StringBuilder urlBuilder = new StringBuilder();
                        while (true) {
                            int bufferLength = reader.read(buffer, 0, buffer.length);
                            if (bufferLength <= 0) {
                                break;
                            }
                            urlBuilder.append(buffer, 0, bufferLength);
                        }
                        Utility.closeQuietly(reader);
                        uriString = urlBuilder.toString();
                        reader2 = reader;
                    } catch (IOException e) {
                        reader = reader2;
                        Utility.closeQuietly(reader);
                    } catch (Throwable th) {
                        th = th;
                        reader = reader2;
                        Utility.closeQuietly(reader);
                        throw th;
                    }
                    Utility.closeQuietly(reader);
                }
                if (redirectExists) {
                    uri2 = Uri.parse(uriString);
                    Utility.closeQuietly(reader2);
                } else {
                    Utility.closeQuietly(reader2);
                }
            } catch (IOException e2) {
            } catch (Throwable th2) {
                th = th2;
            }
        }
        return uri2;
    }

    static void cacheUriRedirect(Uri fromUri, Uri toUri) {
        if (fromUri != null && toUri != null) {
            OutputStream redirectStream = null;
            try {
                FileLruCache cache = getCache();
                redirectStream = cache.openPutStream(fromUri.toString(), REDIRECT_CONTENT_TAG);
                redirectStream.write(toUri.toString().getBytes());
            } catch (IOException e) {
            } finally {
                Utility.closeQuietly(redirectStream);
            }
        }
    }

    static void clearCache() {
        try {
            getCache().clearCache();
        } catch (IOException e) {
            Logger.log(LoggingBehavior.CACHE, 5, TAG, "clearCache failed " + e.getMessage());
        }
    }
}