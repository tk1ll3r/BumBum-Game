package defpackage;

/* JADX INFO: loaded from: classes.dex */
public class ot {
    private static final byte[] a;

    static {
        ot.class.desiredAssertionStatus();
        byte[] bArr = {65, 66, 67, 68, 69, 70, 71, 72, 73, 74, 75, 76, 77, 78, 79, 80, 81, 82, 83, 84, 85, 86, 87, 88, 89, 90, 97, 98, 99, 100, 101, 102, 103, 104, 105, 106, 107, 108, 109, 110, 111, 112, 113, 114, 115, 116, 117, 118, 119, 120, 121, 122, 48, 49, 50, 51, 52, 53, 54, 55, 56, 57, 43, 47};
        byte[] bArr2 = {65, 66, 67, 68, 69, 70, 71, 72, 73, 74, 75, 76, 77, 78, 79, 80, 81, 82, 83, 84, 85, 86, 87, 88, 89, 90, 97, 98, 99, 100, 101, 102, 103, 104, 105, 106, 107, 108, 109, 110, 111, 112, 113, 114, 115, 116, 117, 118, 119, 120, 121, 122, 48, 49, 50, 51, 52, 53, 54, 55, 56, 57, 45, 95};
        a = new byte[]{-9, -9, -9, -9, -9, -9, -9, -9, -9, -5, -5, -9, -9, -5, -9, -9, -9, -9, -9, -9, -9, -9, -9, -9, -9, -9, -9, -9, -9, -9, -9, -9, -5, -9, -9, -9, -9, -9, -9, -9, -9, -9, -9, 62, -9, -9, -9, 63, 52, 53, 54, 55, 56, 57, 58, 59, 60, 61, -9, -9, -9, -1, -9, -9, -9, 0, 1, 2, 3, 4, 5, 6, 7, 8, 9, 10, 11, 12, 13, 14, 15, 16, 17, 18, 19, 20, 21, 22, 23, 24, 25, -9, -9, -9, -9, -9, -9, 26, 27, 28, 29, 30, 31, 32, 33, 34, 35, 36, 37, 38, 39, 40, 41, 42, 43, 44, 45, 46, 47, 48, 49, 50, 51, -9, -9, -9, -9, -9};
        byte[] bArr3 = {-9, -9, -9, -9, -9, -9, -9, -9, -9, -5, -5, -9, -9, -5, -9, -9, -9, -9, -9, -9, -9, -9, -9, -9, -9, -9, -9, -9, -9, -9, -9, -9, -5, -9, -9, -9, -9, -9, -9, -9, -9, -9, -9, -9, -9, 62, -9, -9, 52, 53, 54, 55, 56, 57, 58, 59, 60, 61, -9, -9, -9, -1, -9, -9, -9, 0, 1, 2, 3, 4, 5, 6, 7, 8, 9, 10, 11, 12, 13, 14, 15, 16, 17, 18, 19, 20, 21, 22, 23, 24, 25, -9, -9, -9, -9, 63, -9, 26, 27, 28, 29, 30, 31, 32, 33, 34, 35, 36, 37, 38, 39, 40, 41, 42, 43, 44, 45, 46, 47, 48, 49, 50, 51, -9, -9, -9, -9, -9};
    }

    private ot() {
    }

    private static int a(byte[] bArr, int i, byte[] bArr2, int i2, byte[] bArr3) {
        if (bArr[2] == 61) {
            bArr2[i2] = (byte) ((((bArr3[bArr[0]] << 24) >>> 6) | ((bArr3[bArr[1]] << 24) >>> 12)) >>> 16);
            return 1;
        }
        if (bArr[3] == 61) {
            int i3 = ((bArr3[bArr[1]] << 24) >>> 12) | ((bArr3[bArr[0]] << 24) >>> 6) | ((bArr3[bArr[2]] << 24) >>> 18);
            bArr2[i2] = (byte) (i3 >>> 16);
            bArr2[i2 + 1] = (byte) (i3 >>> 8);
            return 2;
        }
        int i4 = ((bArr3[bArr[1]] << 24) >>> 12) | ((bArr3[bArr[0]] << 24) >>> 6) | ((bArr3[bArr[2]] << 24) >>> 18) | ((bArr3[bArr[3]] << 24) >>> 24);
        bArr2[i2] = (byte) (i4 >> 16);
        bArr2[i2 + 1] = (byte) (i4 >> 8);
        bArr2[i2 + 2] = (byte) i4;
        return 3;
    }

    public static byte[] a(String str) {
        int i;
        int iA;
        byte[] bytes = str.getBytes();
        int length = bytes.length;
        byte[] bArr = a;
        byte[] bArr2 = new byte[((length * 3) / 4) + 2];
        byte[] bArr3 = new byte[4];
        int i2 = 0;
        int i3 = 0;
        int iA2 = 0;
        while (i2 < length) {
            byte b = (byte) (bytes[i2 + 0] & 127);
            byte b2 = bArr[b];
            if (b2 >= -5) {
                if (b2 < -1) {
                    i = i3;
                    iA = iA2;
                } else {
                    if (b == 61) {
                        int i4 = length - i2;
                        byte b3 = (byte) (bytes[(length - 1) + 0] & 127);
                        if (i3 == 0 || i3 == 1) {
                            throw new ou("invalid padding byte '=' at byte offset " + i2);
                        }
                        if ((i3 == 3 && i4 > 2) || (i3 == 4 && i4 > 1)) {
                            throw new ou("padding byte '=' falsely signals end of encoded value at offset " + i2);
                        }
                        if (b3 != 61 && b3 != 10) {
                            throw new ou("encoded value has invalid trailing byte");
                        }
                        break;
                        break;
                    }
                    i = i3 + 1;
                    bArr3[i3] = b;
                    if (i == 4) {
                        iA = a(bArr3, 0, bArr2, iA2, bArr) + iA2;
                        i = 0;
                    } else {
                        iA = iA2;
                    }
                }
                i2++;
                iA2 = iA;
                i3 = i;
            } else {
                throw new ou("Bad Base64 input character at " + i2 + ": " + ((int) bytes[0 + i2]) + "(decimal)");
            }
        }
        if (i3 != 0) {
            if (i3 == 1) {
                throw new ou("single trailing character at offset " + (length - 1));
            }
            bArr3[i3] = 61;
            iA2 += a(bArr3, 0, bArr2, iA2, bArr);
        }
        byte[] bArr4 = new byte[iA2];
        System.arraycopy(bArr2, 0, bArr4, 0, iA2);
        return bArr4;
    }
}