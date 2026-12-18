package com.wsg.dnd.error;

import com.wsg.dnd.sdk.AbstractSdk;
import java.io.ByteArrayOutputStream;
import java.io.IOException;
import java.io.InputStream;
import java.io.UnsupportedEncodingException;
import org.apache.commons.codec.binary.Base64;

/* JADX INFO: loaded from: classes.dex */
public class CryptionUtil {
    public static byte[] Encrypt(String velue, String key) throws UnsupportedEncodingException {
        byte[] bs = velue.getBytes("utf-8");
        return Encrypt(bs, key);
    }

    public static byte[] Encrypt(byte[] bs, String key) throws UnsupportedEncodingException {
        byte[] keys = key.getBytes("utf-8");
        int iRandom = ((int) (Math.random() * ((double) bs.length))) & 255;
        byte KRandom = (byte) (Math.random() * 255.0d);
        byte[] rb = new byte[bs.length + 2];
        for (int i = 0; i < bs.length; i++) {
            if (i < iRandom) {
                bs[i] = (byte) (bs[i] ^ keys[i % keys.length]);
                rb[i] = (byte) (bs[i] ^ KRandom);
            } else {
                if (i == iRandom) {
                    rb[i] = KRandom;
                }
                bs[i] = (byte) (bs[i] ^ keys[i % keys.length]);
                rb[i + 1] = (byte) (bs[i] ^ KRandom);
            }
        }
        rb[rb.length - 1] = (byte) iRandom;
        return rb;
    }

    public static byte[] Decrypt(String velue, String key) throws UnsupportedEncodingException {
        byte[] bs;
        if (velue.indexOf(AbstractSdk.SPLIT_CHAR2) > -1) {
            bs = getByteFromHexString(velue);
        } else {
            bs = velue.getBytes("utf-8");
        }
        return Decrypt(bs, key);
    }

    public static byte[] getByteFromHexString(String data) {
        String[] datas = data.split(AbstractSdk.SPLIT_CHAR2);
        byte[] logData = new byte[datas.length];
        for (int i = 0; i < logData.length; i++) {
            byte a = getByteFromHexString(datas[i].charAt(0));
            byte b = getByteFromHexString(datas[i].charAt(1));
            logData[i] = (byte) (((a & 15) << 4) | (b & 15));
        }
        return logData;
    }

    public static byte getByteFromHexString(char c) {
        char[] mark = {'0', '1', '2', '3', '4', '5', '6', '7', '8', '9', 'A', 'B', 'C', 'D', 'E', 'F'};
        for (byte i = 0; i < mark.length; i = (byte) (i + 1)) {
            if (mark[i] == c) {
                return i;
            }
        }
        return (byte) 0;
    }

    public static byte[] Decrypt(byte[] bs, String key) throws UnsupportedEncodingException {
        byte[] keys = key.getBytes("utf-8");
        int iRandom = bs[bs.length - 1] & 255;
        byte KRandom = bs[iRandom];
        byte[] rb = new byte[bs.length - 2];
        for (int i = 0; i < rb.length; i++) {
            if (i < iRandom) {
                bs[i] = (byte) (bs[i] ^ KRandom);
                rb[i] = (byte) (bs[i] ^ keys[i % keys.length]);
            } else {
                bs[i + 1] = (byte) (bs[i + 1] ^ KRandom);
                rb[i] = (byte) (bs[i + 1] ^ keys[i % keys.length]);
            }
        }
        return rb;
    }

    public static byte[] encrypt64(byte[] bs, String key) throws UnsupportedEncodingException {
        return Base64.encodeBase64(Encrypt(bs, key));
    }

    public static byte[] decrypt64(byte[] bs, String key) throws UnsupportedEncodingException {
        return Decrypt(Base64.decodeBase64(bs), key);
    }

    public static String bytesToHexString(byte[] src) {
        StringBuilder stringBuilder = new StringBuilder("");
        if (src == null || src.length <= 0) {
            return null;
        }
        for (byte b : src) {
            int v = b & 255;
            String hv = Integer.toHexString(v);
            if (hv.length() < 2) {
                stringBuilder.append(0);
            }
            stringBuilder.append(hv);
        }
        return stringBuilder.toString();
    }

    public static String bytesToCodeString(byte[] src) {
        String code = bytesToHexString(src);
        StringBuilder stringBuilder = new StringBuilder(code);
        stringBuilder.insert(15, '-');
        stringBuilder.insert(10, '-');
        stringBuilder.insert(5, '-');
        return stringBuilder.toString().toUpperCase();
    }

    public static byte[] codeStringTobytes(String code) {
        return hexStringToBytes(code.replace("-", ""));
    }

    public static byte[] hexStringToBytes(String hexString) {
        if (hexString == null || hexString.equals("")) {
            return null;
        }
        String hexString2 = hexString.toUpperCase();
        int length = hexString2.length() / 2;
        char[] hexChars = hexString2.toCharArray();
        byte[] data = new byte[length];
        for (int i = 0; i < length; i++) {
            int pos = i * 2;
            data[i] = (byte) ((charToByte(hexChars[pos]) << 4) | charToByte(hexChars[pos + 1]));
        }
        return data;
    }

    private static byte charToByte(char c) {
        return (byte) "0123456789ABCDEF".indexOf(c);
    }

    public static final byte[] inputStream2byte(InputStream inStream) throws IOException {
        ByteArrayOutputStream swapStream = new ByteArrayOutputStream();
        byte[] buff = new byte[100];
        while (true) {
            int rc = inStream.read(buff, 0, 100);
            if (rc > 0) {
                swapStream.write(buff, 0, rc);
            } else {
                byte[] in2b = swapStream.toByteArray();
                return in2b;
            }
        }
    }
}