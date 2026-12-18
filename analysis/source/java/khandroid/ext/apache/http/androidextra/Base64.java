// [jadx java-decompile failed → smali]
// target: khandroid.ext.apache.http.androidextra.Base64
// markers: Method not decompiled; Method dump skipped, instruction units count
// (Java body was an anti-decompile stub; showing smali. Pass smali_fallback=false for the partial Java.)

###### Class khandroid.ext.apache.http.androidextra.Base64 (khandroid.ext.apache.http.androidextra.Base64)
.class public Lkhandroid/ext/apache/http/androidextra/Base64;
.super Ljava/lang/Object;
.source "Base64.java"


# annotations
.annotation system Ldalvik/annotation/MemberClasses;
    value = {
        Lkhandroid/ext/apache/http/androidextra/Base64$Encoder;,
        Lkhandroid/ext/apache/http/androidextra/Base64$Decoder;,
        Lkhandroid/ext/apache/http/androidextra/Base64$Coder;
    }
.end annotation


# static fields
.field static final synthetic $assertionsDisabled:Z

.field public static final CRLF:I = 0x4

.field public static final DEFAULT:I = 0x0

.field public static final NO_CLOSE:I = 0x10

.field public static final NO_PADDING:I = 0x1

.field public static final NO_WRAP:I = 0x2

.field public static final URL_SAFE:I = 0x8


# direct methods
.method static constructor <clinit>()V
    .registers 1

    .prologue
    .line 27
    const-class v0, Lkhandroid/ext/apache/http/androidextra/Base64;

    invoke-virtual {v0}, Ljava/lang/Class;->desiredAssertionStatus()Z

    move-result v0

    if-nez v0, :cond_c

    const/4 v0, 0x1

    :goto_9
    sput-boolean v0, Lkhandroid/ext/apache/http/androidextra/Base64;->$assertionsDisabled:Z

    return-void

    :cond_c
    const/4 v0, 0x0

    goto :goto_9
.end method

.method private constructor <init>()V
    .registers 1

    .prologue
    .line 740
    invoke-direct {p0}, Ljava/lang/Object;-><init>()V

    return-void
.end method

.method public static decode(Ljava/lang/String;I)[B
    .registers 3
    .param p0, "str"    # Ljava/lang/String;
    .param p1, "flags"    # I

    .prologue
    .line 118
    invoke-virtual {p0}, Ljava/lang/String;->getBytes()[B

    move-result-object v0

    invoke-static {v0, p1}, Lkhandroid/ext/apache/http/androidextra/Base64;->decode([BI)[B

    move-result-object v0

    return-object v0
.end method

.method public static decode([BI)[B
    .registers 4
    .param p0, "input"    # [B
    .param p1, "flags"    # I

    .prologue
    .line 136
    const/4 v0, 0x0

    array-length v1, p0

    invoke-static {p0, v0, v1, p1}, Lkhandroid/ext/apache/http/androidextra/Base64;->decode([BIII)[B

    move-result-object v0

    return-object v0
.end method

.method public static decode([BIII)[B
    .registers 9
    .param p0, "input"    # [B
    .param p1, "offset"    # I
    .param p2, "len"    # I
    .param p3, "flags"    # I

    .prologue
    const/4 v4, 0x0

    .line 158
    new-instance v0, Lkhandroid/ext/apache/http/androidextra/Base64$Decoder;

    mul-int/lit8 v2, p2, 0x3

    div-int/lit8 v2, v2, 0x4

    new-array v2, v2, [B

    invoke-direct {v0, p3, v2}, Lkhandroid/ext/apache/http/androidextra/Base64$Decoder;-><init>(I[B)V

    .line 160
    .local v0, "decoder":Lkhandroid/ext/apache/http/androidextra/Base64$Decoder;
    const/4 v2, 0x1

    invoke-virtual {v0, p0, p1, p2, v2}, Lkhandroid/ext/apache/http/androidextra/Base64$Decoder;->process([BIIZ)Z

    move-result v2

    if-nez v2, :cond_1b

    .line 161
    new-instance v2, Ljava/lang/IllegalArgumentException;

    const-string v3, "bad base-64"

    invoke-direct {v2, v3}, Ljava/lang/IllegalArgumentException;-><init>(Ljava/lang/String;)V

    throw v2

    .line 165
    :cond_1b
    iget v2, v0, Lkhandroid/ext/apache/http/androidextra/Base64$Decoder;->op:I

    iget-object v3, v0, Lkhandroid/ext/apache/http/androidextra/Base64$Decoder;->output:[B

    array-length v3, v3

    if-ne v2, v3, :cond_25

    .line 166
    iget-object v1, v0, Lkhandroid/ext/apache/http/androidextra/Base64$Decoder;->output:[B

    .line 173
    :goto_24
    return-object v1

    .line 171
    :cond_25
    iget v2, v0, Lkhandroid/ext/apache/http/androidextra/Base64$Decoder;->op:I

    new-array v1, v2, [B

    .line 172
    .local v1, "temp":[B
    iget-object v2, v0, Lkhandroid/ext/apache/http/androidextra/Base64$Decoder;->output:[B

    iget v3, v0, Lkhandroid/ext/apache/http/androidextra/Base64$Decoder;->op:I

    invoke-static {v2, v4, v1, v4, v3}, Ljava/lang/System;->arraycopy(Ljava/lang/Object;ILjava/lang/Object;II)V

    goto :goto_24
.end method

.method public static encode([BI)[B
    .registers 4
    .param p0, "input"    # [B
    .param p1, "flags"    # I

    .prologue
    .line 494
    const/4 v0, 0x0

    array-length v1, p0

    invoke-static {p0, v0, v1, p1}, Lkhandroid/ext/apache/http/androidextra/Base64;->encode([BIII)[B

    move-result-object v0

    return-object v0
.end method

.method public static encode([BIII)[B
    .registers 9
    .param p0, "input"    # [B
    .param p1, "offset"    # I
    .param p2, "len"    # I
    .param p3, "flags"    # I

    .prologue
    const/4 v3, 0x1

    .line 510
    new-instance v0, Lkhandroid/ext/apache/http/androidextra/Base64$Encoder;

    const/4 v2, 0x0

    invoke-direct {v0, p3, v2}, Lkhandroid/ext/apache/http/androidextra/Base64$Encoder;-><init>(I[B)V

    .line 513
    .local v0, "encoder":Lkhandroid/ext/apache/http/androidextra/Base64$Encoder;
    div-int/lit8 v2, p2, 0x3

    mul-int/lit8 v1, v2, 0x4

    .line 516
    .local v1, "output_len":I
    iget-boolean v2, v0, Lkhandroid/ext/apache/http/androidextra/Base64$Encoder;->do_padding:Z

    if-eqz v2, :cond_3d

    .line 517
    rem-int/lit8 v2, p2, 0x3

    if-lez v2, :cond_15

    .line 518
    add-int/lit8 v1, v1, 0x4

    .line 529
    :cond_15
    :goto_15
    :pswitch_15
    iget-boolean v2, v0, Lkhandroid/ext/apache/http/androidextra/Base64$Encoder;->do_newline:Z

    if-eqz v2, :cond_28

    if-lez p2, :cond_28

    .line 530
    add-int/lit8 v2, p2, -0x1

    div-int/lit8 v2, v2, 0x39

    add-int/lit8 v4, v2, 0x1

    iget-boolean v2, v0, Lkhandroid/ext/apache/http/androidextra/Base64$Encoder;->do_cr:Z

    if-eqz v2, :cond_49

    const/4 v2, 0x2

    :goto_26
    mul-int/2addr v2, v4

    add-int/2addr v1, v2

    .line 534
    :cond_28
    new-array v2, v1, [B

    iput-object v2, v0, Lkhandroid/ext/apache/http/androidextra/Base64$Encoder;->output:[B

    .line 535
    invoke-virtual {v0, p0, p1, p2, v3}, Lkhandroid/ext/apache/http/androidextra/Base64$Encoder;->process([BIIZ)Z

    .line 537
    sget-boolean v2, Lkhandroid/ext/apache/http/androidextra/Base64;->$assertionsDisabled:Z

    if-nez v2, :cond_4b

    iget v2, v0, Lkhandroid/ext/apache/http/androidextra/Base64$Encoder;->op:I

    if-eq v2, v1, :cond_4b

    new-instance v2, Ljava/lang/AssertionError;

    invoke-direct {v2}, Ljava/lang/AssertionError;-><init>()V

    throw v2

    .line 521
    :cond_3d
    rem-int/lit8 v2, p2, 0x3

    packed-switch v2, :pswitch_data_4e

    goto :goto_15

    .line 523
    :pswitch_43
    add-int/lit8 v1, v1, 0x2

    goto :goto_15

    .line 524
    :pswitch_46
    add-int/lit8 v1, v1, 0x3

    goto :goto_15

    :cond_49
    move v2, v3

    .line 530
    goto :goto_26

    .line 539
    :cond_4b
    iget-object v2, v0, Lkhandroid/ext/apache/http/androidextra/Base64$Encoder;->output:[B

    return-object v2

    .line 521
    :pswitch_data_4e
    .packed-switch 0x0
        :pswitch_15
        :pswitch_43
        :pswitch_46
    .end packed-switch
.end method

.method public static encodeToString([BI)Ljava/lang/String;
    .registers 6
    .param p0, "input"    # [B
    .param p1, "flags"    # I

    .prologue
    .line 456
    :try_start_0
    new-instance v1, Ljava/lang/String;

    invoke-static {p0, p1}, Lkhandroid/ext/apache/http/androidextra/Base64;->encode([BI)[B

    move-result-object v2

    const-string v3, "US-ASCII"

    invoke-direct {v1, v2, v3}, Ljava/lang/String;-><init>([BLjava/lang/String;)V
    :try_end_b
    .catch Ljava/io/UnsupportedEncodingException; {:try_start_0 .. :try_end_b} :catch_c

    return-object v1

    .line 457
    :catch_c
    move-exception v0

    .line 459
    .local v0, "e":Ljava/io/UnsupportedEncodingException;
    new-instance v1, Ljava/lang/AssertionError;

    invoke-direct {v1, v0}, Ljava/lang/AssertionError;-><init>(Ljava/lang/Object;)V

    throw v1
.end method

.method public static encodeToString([BIII)Ljava/lang/String;
    .registers 8
    .param p0, "input"    # [B
    .param p1, "offset"    # I
    .param p2, "len"    # I
    .param p3, "flags"    # I

    .prologue
    .line 477
    :try_start_0
    new-instance v1, Ljava/lang/String;

    invoke-static {p0, p1, p2, p3}, Lkhandroid/ext/apache/http/androidextra/Base64;->encode([BIII)[B

    move-result-object v2

    const-string v3, "US-ASCII"

    invoke-direct {v1, v2, v3}, Ljava/lang/String;-><init>([BLjava/lang/String;)V
    :try_end_b
    .catch Ljava/io/UnsupportedEncodingException; {:try_start_0 .. :try_end_b} :catch_c

    return-object v1

    .line 478
    :catch_c
    move-exception v0

    .line 480
    .local v0, "e":Ljava/io/UnsupportedEncodingException;
    new-instance v1, Ljava/lang/AssertionError;

    invoke-direct {v1, v0}, Ljava/lang/AssertionError;-><init>(Ljava/lang/Object;)V

    throw v1
.end method

###### Class khandroid.ext.apache.http.androidextra.Base64.Coder (khandroid.ext.apache.http.androidextra.Base64$Coder)
.class abstract Lkhandroid/ext/apache/http/androidextra/Base64$Coder;
.super Ljava/lang/Object;
.source "Base64.java"


# annotations
.annotation system Ldalvik/annotation/EnclosingClass;
    value = Lkhandroid/ext/apache/http/androidextra/Base64;
.end annotation

.annotation system Ldalvik/annotation/InnerClass;
    accessFlags = 0x408
    name = "Coder"
.end annotation


# instance fields
.field public op:I

.field public output:[B


# direct methods
.method constructor <init>()V
    .registers 1

    .prologue
    .line 71
    invoke-direct {p0}, Ljava/lang/Object;-><init>()V

    return-void
.end method


# virtual methods
.method public abstract maxOutputSize(I)I
.end method

.method public abstract process([BIIZ)Z
.end method

###### Class khandroid.ext.apache.http.androidextra.Base64.Decoder (khandroid.ext.apache.http.androidextra.Base64$Decoder)
.class Lkhandroid/ext/apache/http/androidextra/Base64$Decoder;
.super Lkhandroid/ext/apache/http/androidextra/Base64$Coder;
.source "Base64.java"


# annotations
.annotation system Ldalvik/annotation/EnclosingClass;
    value = Lkhandroid/ext/apache/http/androidextra/Base64;
.end annotation

.annotation system Ldalvik/annotation/InnerClass;
    accessFlags = 0x8
    name = "Decoder"
.end annotation


# static fields
.field private static final DECODE:[I

.field private static final DECODE_WEBSAFE:[I

.field private static final EQUALS:I = -0x2

.field private static final SKIP:I = -0x1


# instance fields
.field private final alphabet:[I

.field private state:I

.field private value:I


# direct methods
.method static constructor <clinit>()V
    .registers 2

    .prologue
    const/16 v1, 0x100

    .line 181
    new-array v0, v1, [I

    fill-array-data v0, :array_12

    sput-object v0, Lkhandroid/ext/apache/http/androidextra/Base64$Decoder;->DECODE:[I

    .line 204
    new-array v0, v1, [I

    fill-array-data v0, :array_216

    sput-object v0, Lkhandroid/ext/apache/http/androidextra/Base64$Decoder;->DECODE_WEBSAFE:[I

    return-void

    .line 181
    nop

    :array_12
    .array-data 4
        -0x1
        -0x1
        -0x1
        -0x1
        -0x1
        -0x1
        -0x1
        -0x1
        -0x1
        -0x1
        -0x1
        -0x1
        -0x1
        -0x1
        -0x1
        -0x1
        -0x1
        -0x1
        -0x1
        -0x1
        -0x1
        -0x1
        -0x1
        -0x1
        -0x1
        -0x1
        -0x1
        -0x1
        -0x1
        -0x1
        -0x1
        -0x1
        -0x1
        -0x1
        -0x1
        -0x1
        -0x1
        -0x1
        -0x1
        -0x1
        -0x1
        -0x1
        -0x1
        0x3e
        -0x1
        -0x1
        -0x1
        0x3f
        0x34
        0x35
        0x36
        0x37
        0x38
        0x39
        0x3a
        0x3b
        0x3c
        0x3d
        -0x1
        -0x1
        -0x1
        -0x2
        -0x1
        -0x1
        -0x1
        0x0
        0x1
        0x2
        0x3
        0x4
        0x5
        0x6
        0x7
        0x8
        0x9
        0xa
        0xb
        0xc
        0xd
        0xe
        0xf
        0x10
        0x11
        0x12
        0x13
        0x14
        0x15
        0x16
        0x17
        0x18
        0x19
        -0x1
        -0x1
        -0x1
        -0x1
        -0x1
        -0x1
        0x1a
        0x1b
        0x1c
        0x1d
        0x1e
        0x1f
        0x20
        0x21
        0x22
        0x23
        0x24
        0x25
        0x26
        0x27
        0x28
        0x29
        0x2a
        0x2b
        0x2c
        0x2d
        0x2e
        0x2f
        0x30
        0x31
        0x32
        0x33
        -0x1
        -0x1
        -0x1
        -0x1
        -0x1
        -0x1
        -0x1
        -0x1
        -0x1
        -0x1
        -0x1
        -0x1
        -0x1
        -0x1
        -0x1
        -0x1
        -0x1
        -0x1
        -0x1
        -0x1
        -0x1
        -0x1
        -0x1
        -0x1
        -0x1
        -0x1
        -0x1
        -0x1
        -0x1
        -0x1
        -0x1
        -0x1
        -0x1
        -0x1
        -0x1
        -0x1
        -0x1
        -0x1
        -0x1
        -0x1
        -0x1
        -0x1
        -0x1
        -0x1
        -0x1
        -0x1
        -0x1
        -0x1
        -0x1
        -0x1
        -0x1
        -0x1
        -0x1
        -0x1
        -0x1
        -0x1
        -0x1
        -0x1
        -0x1
        -0x1
        -0x1
        -0x1
        -0x1
        -0x1
        -0x1
        -0x1
        -0x1
        -0x1
        -0x1
        -0x1
        -0x1
        -0x1
        -0x1
        -0x1
        -0x1
        -0x1
        -0x1
        -0x1
        -0x1
        -0x1
        -0x1
        -0x1
        -0x1
        -0x1
        -0x1
        -0x1
        -0x1
        -0x1
        -0x1
        -0x1
        -0x1
        -0x1
        -0x1
        -0x1
        -0x1
        -0x1
        -0x1
        -0x1
        -0x1
        -0x1
        -0x1
        -0x1
        -0x1
        -0x1
        -0x1
        -0x1
        -0x1
        -0x1
        -0x1
        -0x1
        -0x1
        -0x1
        -0x1
        -0x1
        -0x1
        -0x1
        -0x1
        -0x1
        -0x1
        -0x1
        -0x1
        -0x1
        -0x1
        -0x1
        -0x1
        -0x1
        -0x1
        -0x1
        -0x1
        -0x1
        -0x1
        -0x1
        -0x1
    .end array-data

    .line 204
    :array_216
    .array-data 4
        -0x1
        -0x1
        -0x1
        -0x1
        -0x1
        -0x1
        -0x1
        -0x1
        -0x1
        -0x1
        -0x1
        -0x1
        -0x1
        -0x1
        -0x1
        -0x1
        -0x1
        -0x1
        -0x1
        -0x1
        -0x1
        -0x1
        -0x1
        -0x1
        -0x1
        -0x1
        -0x1
        -0x1
        -0x1
        -0x1
        -0x1
        -0x1
        -0x1
        -0x1
        -0x1
        -0x1
        -0x1
        -0x1
        -0x1
        -0x1
        -0x1
        -0x1
        -0x1
        -0x1
        -0x1
        0x3e
        -0x1
        -0x1
        0x34
        0x35
        0x36
        0x37
        0x38
        0x39
        0x3a
        0x3b
        0x3c
        0x3d
        -0x1
        -0x1
        -0x1
        -0x2
        -0x1
        -0x1
        -0x1
        0x0
        0x1
        0x2
        0x3
        0x4
        0x5
        0x6
        0x7
        0x8
        0x9
        0xa
        0xb
        0xc
        0xd
        0xe
        0xf
        0x10
        0x11
        0x12
        0x13
        0x14
        0x15
        0x16
        0x17
        0x18
        0x19
        -0x1
        -0x1
        -0x1
        -0x1
        0x3f
        -0x1
        0x1a
        0x1b
        0x1c
        0x1d
        0x1e
        0x1f
        0x20
        0x21
        0x22
        0x23
        0x24
        0x25
        0x26
        0x27
        0x28
        0x29
        0x2a
        0x2b
        0x2c
        0x2d
        0x2e
        0x2f
        0x30
        0x31
        0x32
        0x33
        -0x1
        -0x1
        -0x1
        -0x1
        -0x1
        -0x1
        -0x1
        -0x1
        -0x1
        -0x1
        -0x1
        -0x1
        -0x1
        -0x1
        -0x1
        -0x1
        -0x1
        -0x1
        -0x1
        -0x1
        -0x1
        -0x1
        -0x1
        -0x1
        -0x1
        -0x1
        -0x1
        -0x1
        -0x1
        -0x1
        -0x1
        -0x1
        -0x1
        -0x1
        -0x1
        -0x1
        -0x1
        -0x1
        -0x1
        -0x1
        -0x1
        -0x1
        -0x1
        -0x1
        -0x1
        -0x1
        -0x1
        -0x1
        -0x1
        -0x1
        -0x1
        -0x1
        -0x1
        -0x1
        -0x1
        -0x1
        -0x1
        -0x1
        -0x1
        -0x1
        -0x1
        -0x1
        -0x1
        -0x1
        -0x1
        -0x1
        -0x1
        -0x1
        -0x1
        -0x1
        -0x1
        -0x1
        -0x1
        -0x1
        -0x1
        -0x1
        -0x1
        -0x1
        -0x1
        -0x1
        -0x1
        -0x1
        -0x1
        -0x1
        -0x1
        -0x1
        -0x1
        -0x1
        -0x1
        -0x1
        -0x1
        -0x1
        -0x1
        -0x1
        -0x1
        -0x1
        -0x1
        -0x1
        -0x1
        -0x1
        -0x1
        -0x1
        -0x1
        -0x1
        -0x1
        -0x1
        -0x1
        -0x1
        -0x1
        -0x1
        -0x1
        -0x1
        -0x1
        -0x1
        -0x1
        -0x1
        -0x1
        -0x1
        -0x1
        -0x1
        -0x1
        -0x1
        -0x1
        -0x1
        -0x1
        -0x1
        -0x1
        -0x1
        -0x1
        -0x1
        -0x1
        -0x1
        -0x1
    .end array-data
.end method

.method public constructor <init>(I[B)V
    .registers 5
    .param p1, "flags"    # I
    .param p2, "output"    # [B

    .prologue
    const/4 v1, 0x0

    .line 241
    invoke-direct {p0}, Lkhandroid/ext/apache/http/androidextra/Base64$Coder;-><init>()V

    .line 242
    iput-object p2, p0, Lkhandroid/ext/apache/http/androidextra/Base64$Decoder;->output:[B

    .line 244
    and-int/lit8 v0, p1, 0x8

    if-nez v0, :cond_13

    sget-object v0, Lkhandroid/ext/apache/http/androidextra/Base64$Decoder;->DECODE:[I

    :goto_c
    iput-object v0, p0, Lkhandroid/ext/apache/http/androidextra/Base64$Decoder;->alphabet:[I

    .line 245
    iput v1, p0, Lkhandroid/ext/apache/http/androidextra/Base64$Decoder;->state:I

    .line 246
    iput v1, p0, Lkhandroid/ext/apache/http/androidextra/Base64$Decoder;->value:I

    .line 247
    return-void

    .line 244
    :cond_13
    sget-object v0, Lkhandroid/ext/apache/http/androidextra/Base64$Decoder;->DECODE_WEBSAFE:[I

    goto :goto_c
.end method


# virtual methods
.method public maxOutputSize(I)I
    .registers 3
    .param p1, "len"    # I

    .prologue
    .line 254
    mul-int/lit8 v0, p1, 0x3

    div-int/lit8 v0, v0, 0x4

    add-int/lit8 v0, v0, 0xa

    return v0
.end method

.method public process([BIIZ)Z
    .registers 16
    .param p1, "input"    # [B
    .param p2, "offset"    # I
    .param p3, "len"    # I
    .param p4, "finish"    # Z

    .prologue
    .line 264
    iget v9, p0, Lkhandroid/ext/apache/http/androidextra/Base64$Decoder;->state:I

    const/4 v10, 0x6

    if-ne v9, v10, :cond_7

    const/4 v9, 0x0

    .line 437
    :goto_6
    return v9

    .line 266
    :cond_7
    move v5, p2

    .line 267
    .local v5, "p":I
    add-int/2addr p3, p2

    .line 274
    iget v7, p0, Lkhandroid/ext/apache/http/androidextra/Base64$Decoder;->state:I

    .line 275
    .local v7, "state":I
    iget v8, p0, Lkhandroid/ext/apache/http/androidextra/Base64$Decoder;->value:I

    .line 276
    .local v8, "value":I
    const/4 v2, 0x0

    .line 277
    .local v2, "op":I
    iget-object v4, p0, Lkhandroid/ext/apache/http/androidextra/Base64$Decoder;->output:[B

    .line 278
    .local v4, "output":[B
    iget-object v0, p0, Lkhandroid/ext/apache/http/androidextra/Base64$Decoder;->alphabet:[I

    .line 280
    .local v0, "alphabet":[I
    :goto_12
    if-ge v5, p3, :cond_133

    .line 295
    if-nez v7, :cond_67

    .line 300
    :goto_16
    add-int/lit8 v9, v5, 0x4

    if-gt v9, p3, :cond_5a

    aget-byte v9, p1, v5

    and-int/lit16 v9, v9, 0xff

    aget v9, v0, v9

    shl-int/lit8 v9, v9, 0x12

    add-int/lit8 v10, v5, 0x1

    aget-byte v10, p1, v10

    and-int/lit16 v10, v10, 0xff

    aget v10, v0, v10

    shl-int/lit8 v10, v10, 0xc

    or-int/2addr v9, v10

    add-int/lit8 v10, v5, 0x2

    aget-byte v10, p1, v10

    and-int/lit16 v10, v10, 0xff

    aget v10, v0, v10

    shl-int/lit8 v10, v10, 0x6

    or-int/2addr v9, v10

    add-int/lit8 v10, v5, 0x3

    aget-byte v10, p1, v10

    and-int/lit16 v10, v10, 0xff

    aget v10, v0, v10

    or-int v8, v9, v10

    if-ltz v8, :cond_5a

    .line 301
    add-int/lit8 v9, v2, 0x2

    int-to-byte v10, v8

    aput-byte v10, v4, v9

    .line 302
    add-int/lit8 v9, v2, 0x1

    shr-int/lit8 v10, v8, 0x8

    int-to-byte v10, v10

    aput-byte v10, v4, v9

    .line 303
    shr-int/lit8 v9, v8, 0x10

    int-to-byte v9, v9

    aput-byte v9, v4, v2

    .line 304
    add-int/lit8 v2, v2, 0x3

    .line 305
    add-int/lit8 v5, v5, 0x4

    goto :goto_16

    .line 307
    :cond_5a
    if-lt v5, p3, :cond_67

    move v3, v2

    .line 393
    .end local v2    # "op":I
    .local v3, "op":I
    :goto_5d
    if-nez p4, :cond_102

    .line 396
    iput v7, p0, Lkhandroid/ext/apache/http/androidextra/Base64$Decoder;->state:I

    .line 397
    iput v8, p0, Lkhandroid/ext/apache/http/androidextra/Base64$Decoder;->value:I

    .line 398
    iput v3, p0, Lkhandroid/ext/apache/http/androidextra/Base64$Decoder;->op:I

    .line 399
    const/4 v9, 0x1

    goto :goto_6

    .line 315
    .end local v3    # "op":I
    .restart local v2    # "op":I
    :cond_67
    add-int/lit8 v6, v5, 0x1

    .end local v5    # "p":I
    .local v6, "p":I
    aget-byte v9, p1, v5

    and-int/lit16 v9, v9, 0xff

    aget v1, v0, v9

    .line 317
    .local v1, "d":I
    packed-switch v7, :pswitch_data_136

    :cond_72
    :goto_72
    move v5, v6

    .line 391
    .end local v6    # "p":I
    .restart local v5    # "p":I
    goto :goto_12

    .line 319
    .end local v5    # "p":I
    .restart local v6    # "p":I
    :pswitch_74
    if-ltz v1, :cond_7a

    .line 320
    move v8, v1

    .line 321
    add-int/lit8 v7, v7, 0x1

    goto :goto_72

    .line 322
    :cond_7a
    const/4 v9, -0x1

    if-eq v1, v9, :cond_72

    .line 323
    const/4 v9, 0x6

    iput v9, p0, Lkhandroid/ext/apache/http/androidextra/Base64$Decoder;->state:I

    .line 324
    const/4 v9, 0x0

    goto :goto_6

    .line 329
    :pswitch_82
    if-ltz v1, :cond_8b

    .line 330
    shl-int/lit8 v9, v8, 0x6

    or-int v8, v9, v1

    .line 331
    add-int/lit8 v7, v7, 0x1

    goto :goto_72

    .line 332
    :cond_8b
    const/4 v9, -0x1

    if-eq v1, v9, :cond_72

    .line 333
    const/4 v9, 0x6

    iput v9, p0, Lkhandroid/ext/apache/http/androidextra/Base64$Decoder;->state:I

    .line 334
    const/4 v9, 0x0

    goto/16 :goto_6

    .line 339
    :pswitch_94
    if-ltz v1, :cond_9d

    .line 340
    shl-int/lit8 v9, v8, 0x6

    or-int v8, v9, v1

    .line 341
    add-int/lit8 v7, v7, 0x1

    goto :goto_72

    .line 342
    :cond_9d
    const/4 v9, -0x2

    if-ne v1, v9, :cond_aa

    .line 345
    add-int/lit8 v3, v2, 0x1

    .end local v2    # "op":I
    .restart local v3    # "op":I
    shr-int/lit8 v9, v8, 0x4

    int-to-byte v9, v9

    aput-byte v9, v4, v2

    .line 346
    const/4 v7, 0x4

    move v2, v3

    .end local v3    # "op":I
    .restart local v2    # "op":I
    goto :goto_72

    .line 347
    :cond_aa
    const/4 v9, -0x1

    if-eq v1, v9, :cond_72

    .line 348
    const/4 v9, 0x6

    iput v9, p0, Lkhandroid/ext/apache/http/androidextra/Base64$Decoder;->state:I

    .line 349
    const/4 v9, 0x0

    goto/16 :goto_6

    .line 354
    :pswitch_b3
    if-ltz v1, :cond_ce

    .line 356
    shl-int/lit8 v9, v8, 0x6

    or-int v8, v9, v1

    .line 357
    add-int/lit8 v9, v2, 0x2

    int-to-byte v10, v8

    aput-byte v10, v4, v9

    .line 358
    add-int/lit8 v9, v2, 0x1

    shr-int/lit8 v10, v8, 0x8

    int-to-byte v10, v10

    aput-byte v10, v4, v9

    .line 359
    shr-int/lit8 v9, v8, 0x10

    int-to-byte v9, v9

    aput-byte v9, v4, v2

    .line 360
    add-int/lit8 v2, v2, 0x3

    .line 361
    const/4 v7, 0x0

    goto :goto_72

    .line 362
    :cond_ce
    const/4 v9, -0x2

    if-ne v1, v9, :cond_e1

    .line 365
    add-int/lit8 v9, v2, 0x1

    shr-int/lit8 v10, v8, 0x2

    int-to-byte v10, v10

    aput-byte v10, v4, v9

    .line 366
    shr-int/lit8 v9, v8, 0xa

    int-to-byte v9, v9

    aput-byte v9, v4, v2

    .line 367
    add-int/lit8 v2, v2, 0x2

    .line 368
    const/4 v7, 0x5

    goto :goto_72

    .line 369
    :cond_e1
    const/4 v9, -0x1

    if-eq v1, v9, :cond_72

    .line 370
    const/4 v9, 0x6

    iput v9, p0, Lkhandroid/ext/apache/http/androidextra/Base64$Decoder;->state:I

    .line 371
    const/4 v9, 0x0

    goto/16 :goto_6

    .line 376
    :pswitch_ea
    const/4 v9, -0x2

    if-ne v1, v9, :cond_f0

    .line 377
    add-int/lit8 v7, v7, 0x1

    goto :goto_72

    .line 378
    :cond_f0
    const/4 v9, -0x1

    if-eq v1, v9, :cond_72

    .line 379
    const/4 v9, 0x6

    iput v9, p0, Lkhandroid/ext/apache/http/androidextra/Base64$Decoder;->state:I

    .line 380
    const/4 v9, 0x0

    goto/16 :goto_6

    .line 385
    :pswitch_f9
    const/4 v9, -0x1

    if-eq v1, v9, :cond_72

    .line 386
    const/4 v9, 0x6

    iput v9, p0, Lkhandroid/ext/apache/http/androidextra/Base64$Decoder;->state:I

    .line 387
    const/4 v9, 0x0

    goto/16 :goto_6

    .line 405
    .end local v1    # "d":I
    .end local v2    # "op":I
    .end local v6    # "p":I
    .restart local v3    # "op":I
    .restart local v5    # "p":I
    :cond_102
    packed-switch v7, :pswitch_data_146

    move v2, v3

    .line 435
    .end local v3    # "op":I
    .restart local v2    # "op":I
    :goto_106
    iput v7, p0, Lkhandroid/ext/apache/http/androidextra/Base64$Decoder;->state:I

    .line 436
    iput v2, p0, Lkhandroid/ext/apache/http/androidextra/Base64$Decoder;->op:I

    .line 437
    const/4 v9, 0x1

    goto/16 :goto_6

    .end local v2    # "op":I
    .restart local v3    # "op":I
    :pswitch_10d
    move v2, v3

    .line 408
    .end local v3    # "op":I
    .restart local v2    # "op":I
    goto :goto_106

    .line 412
    .end local v2    # "op":I
    .restart local v3    # "op":I
    :pswitch_10f
    const/4 v9, 0x6

    iput v9, p0, Lkhandroid/ext/apache/http/androidextra/Base64$Decoder;->state:I

    .line 413
    const/4 v9, 0x0

    goto/16 :goto_6

    .line 417
    :pswitch_115
    add-int/lit8 v2, v3, 0x1

    .end local v3    # "op":I
    .restart local v2    # "op":I
    shr-int/lit8 v9, v8, 0x4

    int-to-byte v9, v9

    aput-byte v9, v4, v3

    goto :goto_106

    .line 422
    .end local v2    # "op":I
    .restart local v3    # "op":I
    :pswitch_11d
    add-int/lit8 v2, v3, 0x1

    .end local v3    # "op":I
    .restart local v2    # "op":I
    shr-int/lit8 v9, v8, 0xa

    int-to-byte v9, v9

    aput-byte v9, v4, v3

    .line 423
    add-int/lit8 v3, v2, 0x1

    .end local v2    # "op":I
    .restart local v3    # "op":I
    shr-int/lit8 v9, v8, 0x2

    int-to-byte v9, v9

    aput-byte v9, v4, v2

    move v2, v3

    .line 424
    .end local v3    # "op":I
    .restart local v2    # "op":I
    goto :goto_106

    .line 427
    .end local v2    # "op":I
    .restart local v3    # "op":I
    :pswitch_12d
    const/4 v9, 0x6

    iput v9, p0, Lkhandroid/ext/apache/http/androidextra/Base64$Decoder;->state:I

    .line 428
    const/4 v9, 0x0

    goto/16 :goto_6

    .end local v3    # "op":I
    .restart local v2    # "op":I
    :cond_133
    move v3, v2

    .end local v2    # "op":I
    .restart local v3    # "op":I
    goto/16 :goto_5d

    .line 317
    :pswitch_data_136
    .packed-switch 0x0
        :pswitch_74
        :pswitch_82
        :pswitch_94
        :pswitch_b3
        :pswitch_ea
        :pswitch_f9
    .end packed-switch

    .line 405
    :pswitch_data_146
    .packed-switch 0x0
        :pswitch_10d
        :pswitch_10f
        :pswitch_115
        :pswitch_11d
        :pswitch_12d
    .end packed-switch
.end method

###### Class khandroid.ext.apache.http.androidextra.Base64.Encoder (khandroid.ext.apache.http.androidextra.Base64$Encoder)
.class Lkhandroid/ext/apache/http/androidextra/Base64$Encoder;
.super Lkhandroid/ext/apache/http/androidextra/Base64$Coder;
.source "Base64.java"


# annotations
.annotation system Ldalvik/annotation/EnclosingClass;
    value = Lkhandroid/ext/apache/http/androidextra/Base64;
.end annotation

.annotation system Ldalvik/annotation/InnerClass;
    accessFlags = 0x8
    name = "Encoder"
.end annotation


# static fields
.field static final synthetic $assertionsDisabled:Z

.field private static final ENCODE:[B

.field private static final ENCODE_WEBSAFE:[B

.field public static final LINE_GROUPS:I = 0x13


# instance fields
.field private final alphabet:[B

.field private count:I

.field public final do_cr:Z

.field public final do_newline:Z

.field public final do_padding:Z

.field private final tail:[B

.field tailLen:I


# direct methods
.method static constructor <clinit>()V
    .registers 2

    .prologue
    const/16 v1, 0x40

    .line 542
    const-class v0, Lkhandroid/ext/apache/http/androidextra/Base64;

    invoke-virtual {v0}, Ljava/lang/Class;->desiredAssertionStatus()Z

    move-result v0

    if-nez v0, :cond_1c

    const/4 v0, 0x1

    :goto_b
    sput-boolean v0, Lkhandroid/ext/apache/http/androidextra/Base64$Encoder;->$assertionsDisabled:Z

    .line 554
    new-array v0, v1, [B

    fill-array-data v0, :array_1e

    sput-object v0, Lkhandroid/ext/apache/http/androidextra/Base64$Encoder;->ENCODE:[B

    .line 565
    new-array v0, v1, [B

    fill-array-data v0, :array_42

    sput-object v0, Lkhandroid/ext/apache/http/androidextra/Base64$Encoder;->ENCODE_WEBSAFE:[B

    return-void

    .line 542
    :cond_1c
    const/4 v0, 0x0

    goto :goto_b

    .line 554
    :array_1e
    .array-data 1
        0x41t
        0x42t
        0x43t
        0x44t
        0x45t
        0x46t
        0x47t
        0x48t
        0x49t
        0x4at
        0x4bt
        0x4ct
        0x4dt
        0x4et
        0x4ft
        0x50t
        0x51t
        0x52t
        0x53t
        0x54t
        0x55t
        0x56t
        0x57t
        0x58t
        0x59t
        0x5at
        0x61t
        0x62t
        0x63t
        0x64t
        0x65t
        0x66t
        0x67t
        0x68t
        0x69t
        0x6at
        0x6bt
        0x6ct
        0x6dt
        0x6et
        0x6ft
        0x70t
        0x71t
        0x72t
        0x73t
        0x74t
        0x75t
        0x76t
        0x77t
        0x78t
        0x79t
        0x7at
        0x30t
        0x31t
        0x32t
        0x33t
        0x34t
        0x35t
        0x36t
        0x37t
        0x38t
        0x39t
        0x2bt
        0x2ft
    .end array-data

    .line 565
    :array_42
    .array-data 1
        0x41t
        0x42t
        0x43t
        0x44t
        0x45t
        0x46t
        0x47t
        0x48t
        0x49t
        0x4at
        0x4bt
        0x4ct
        0x4dt
        0x4et
        0x4ft
        0x50t
        0x51t
        0x52t
        0x53t
        0x54t
        0x55t
        0x56t
        0x57t
        0x58t
        0x59t
        0x5at
        0x61t
        0x62t
        0x63t
        0x64t
        0x65t
        0x66t
        0x67t
        0x68t
        0x69t
        0x6at
        0x6bt
        0x6ct
        0x6dt
        0x6et
        0x6ft
        0x70t
        0x71t
        0x72t
        0x73t
        0x74t
        0x75t
        0x76t
        0x77t
        0x78t
        0x79t
        0x7at
        0x30t
        0x31t
        0x32t
        0x33t
        0x34t
        0x35t
        0x36t
        0x37t
        0x38t
        0x39t
        0x2dt
        0x5ft
    .end array-data
.end method

.method public constructor <init>(I[B)V
    .registers 6
    .param p1, "flags"    # I
    .param p2, "output"    # [B

    .prologue
    const/4 v1, 0x1

    const/4 v2, 0x0

    .line 581
    invoke-direct {p0}, Lkhandroid/ext/apache/http/androidextra/Base64$Coder;-><init>()V

    .line 582
    iput-object p2, p0, Lkhandroid/ext/apache/http/androidextra/Base64$Encoder;->output:[B

    .line 584
    and-int/lit8 v0, p1, 0x1

    if-nez v0, :cond_33

    move v0, v1

    :goto_c
    iput-boolean v0, p0, Lkhandroid/ext/apache/http/androidextra/Base64$Encoder;->do_padding:Z

    .line 585
    and-int/lit8 v0, p1, 0x2

    if-nez v0, :cond_35

    move v0, v1

    :goto_13
    iput-boolean v0, p0, Lkhandroid/ext/apache/http/androidextra/Base64$Encoder;->do_newline:Z

    .line 586
    and-int/lit8 v0, p1, 0x4

    if-eqz v0, :cond_37

    :goto_19
    iput-boolean v1, p0, Lkhandroid/ext/apache/http/androidextra/Base64$Encoder;->do_cr:Z

    .line 587
    and-int/lit8 v0, p1, 0x8

    if-nez v0, :cond_39

    sget-object v0, Lkhandroid/ext/apache/http/androidextra/Base64$Encoder;->ENCODE:[B

    :goto_21
    iput-object v0, p0, Lkhandroid/ext/apache/http/androidextra/Base64$Encoder;->alphabet:[B

    .line 589
    const/4 v0, 0x2

    new-array v0, v0, [B

    iput-object v0, p0, Lkhandroid/ext/apache/http/androidextra/Base64$Encoder;->tail:[B

    .line 590
    iput v2, p0, Lkhandroid/ext/apache/http/androidextra/Base64$Encoder;->tailLen:I

    .line 592
    iget-boolean v0, p0, Lkhandroid/ext/apache/http/androidextra/Base64$Encoder;->do_newline:Z

    if-eqz v0, :cond_3c

    const/16 v0, 0x13

    :goto_30
    iput v0, p0, Lkhandroid/ext/apache/http/androidextra/Base64$Encoder;->count:I

    .line 593
    return-void

    :cond_33
    move v0, v2

    .line 584
    goto :goto_c

    :cond_35
    move v0, v2

    .line 585
    goto :goto_13

    :cond_37
    move v1, v2

    .line 586
    goto :goto_19

    .line 587
    :cond_39
    sget-object v0, Lkhandroid/ext/apache/http/androidextra/Base64$Encoder;->ENCODE_WEBSAFE:[B

    goto :goto_21

    .line 592
    :cond_3c
    const/4 v0, -0x1

    goto :goto_30
.end method


# virtual methods
.method public maxOutputSize(I)I
    .registers 3
    .param p1, "len"    # I

    .prologue
    .line 600
    mul-int/lit8 v0, p1, 0x8

    div-int/lit8 v0, v0, 0x5

    add-int/lit8 v0, v0, 0xa

    return v0
.end method

.method public process([BIIZ)Z
    .registers 19
    .param p1, "input"    # [B
    .param p2, "offset"    # I
    .param p3, "len"    # I
    .param p4, "finish"    # Z

    .prologue
    .line 605
    iget-object v1, p0, Lkhandroid/ext/apache/http/androidextra/Base64$Encoder;->alphabet:[B

    .line 606
    .local v1, "alphabet":[B
    iget-object v5, p0, Lkhandroid/ext/apache/http/androidextra/Base64$Encoder;->output:[B

    .line 607
    .local v5, "output":[B
    const/4 v3, 0x0

    .line 608
    .local v3, "op":I
    iget v2, p0, Lkhandroid/ext/apache/http/androidextra/Base64$Encoder;->count:I

    .line 610
    .local v2, "count":I
    move/from16 v6, p2

    .line 611
    .local v6, "p":I
    add-int p3, p3, p2

    .line 612
    const/4 v10, -0x1

    .line 618
    .local v10, "v":I
    iget v11, p0, Lkhandroid/ext/apache/http/androidextra/Base64$Encoder;->tailLen:I

    packed-switch v11, :pswitch_data_24c

    .line 645
    :cond_11
    :goto_11
    :pswitch_11
    const/4 v11, -0x1

    if-eq v10, v11, :cond_247

    .line 646
    add-int/lit8 v4, v3, 0x1

    .end local v3    # "op":I
    .local v4, "op":I
    shr-int/lit8 v11, v10, 0x12

    and-int/lit8 v11, v11, 0x3f

    aget-byte v11, v1, v11

    aput-byte v11, v5, v3

    .line 647
    add-int/lit8 v3, v4, 0x1

    .end local v4    # "op":I
    .restart local v3    # "op":I
    shr-int/lit8 v11, v10, 0xc

    and-int/lit8 v11, v11, 0x3f

    aget-byte v11, v1, v11

    aput-byte v11, v5, v4

    .line 648
    add-int/lit8 v4, v3, 0x1

    .end local v3    # "op":I
    .restart local v4    # "op":I
    shr-int/lit8 v11, v10, 0x6

    and-int/lit8 v11, v11, 0x3f

    aget-byte v11, v1, v11

    aput-byte v11, v5, v3

    .line 649
    add-int/lit8 v3, v4, 0x1

    .end local v4    # "op":I
    .restart local v3    # "op":I
    and-int/lit8 v11, v10, 0x3f

    aget-byte v11, v1, v11

    aput-byte v11, v5, v4

    .line 650
    add-int/lit8 v2, v2, -0x1

    if-nez v2, :cond_247

    .line 651
    iget-boolean v11, p0, Lkhandroid/ext/apache/http/androidextra/Base64$Encoder;->do_cr:Z

    if-eqz v11, :cond_49

    add-int/lit8 v4, v3, 0x1

    .end local v3    # "op":I
    .restart local v4    # "op":I
    const/16 v11, 0xd

    aput-byte v11, v5, v3

    move v3, v4

    .line 652
    .end local v4    # "op":I
    .restart local v3    # "op":I
    :cond_49
    add-int/lit8 v4, v3, 0x1

    .end local v3    # "op":I
    .restart local v4    # "op":I
    const/16 v11, 0xa

    aput-byte v11, v5, v3

    .line 653
    const/16 v2, 0x13

    move v7, v6

    .line 662
    .end local v6    # "p":I
    .local v7, "p":I
    :goto_52
    add-int/lit8 v11, v7, 0x3

    move/from16 v0, p3

    if-gt v11, v0, :cond_fc

    .line 663
    aget-byte v11, p1, v7

    and-int/lit16 v11, v11, 0xff

    shl-int/lit8 v11, v11, 0x10

    add-int/lit8 v12, v7, 0x1

    aget-byte v12, p1, v12

    and-int/lit16 v12, v12, 0xff

    shl-int/lit8 v12, v12, 0x8

    or-int/2addr v11, v12

    add-int/lit8 v12, v7, 0x2

    aget-byte v12, p1, v12

    and-int/lit16 v12, v12, 0xff

    or-int v10, v11, v12

    .line 666
    shr-int/lit8 v11, v10, 0x12

    and-int/lit8 v11, v11, 0x3f

    aget-byte v11, v1, v11

    aput-byte v11, v5, v4

    .line 667
    add-int/lit8 v11, v4, 0x1

    shr-int/lit8 v12, v10, 0xc

    and-int/lit8 v12, v12, 0x3f

    aget-byte v12, v1, v12

    aput-byte v12, v5, v11

    .line 668
    add-int/lit8 v11, v4, 0x2

    shr-int/lit8 v12, v10, 0x6

    and-int/lit8 v12, v12, 0x3f

    aget-byte v12, v1, v12

    aput-byte v12, v5, v11

    .line 669
    add-int/lit8 v11, v4, 0x3

    and-int/lit8 v12, v10, 0x3f

    aget-byte v12, v1, v12

    aput-byte v12, v5, v11

    .line 670
    add-int/lit8 v6, v7, 0x3

    .line 671
    .end local v7    # "p":I
    .restart local v6    # "p":I
    add-int/lit8 v3, v4, 0x4

    .line 672
    .end local v4    # "op":I
    .restart local v3    # "op":I
    add-int/lit8 v2, v2, -0x1

    if-nez v2, :cond_247

    .line 673
    iget-boolean v11, p0, Lkhandroid/ext/apache/http/androidextra/Base64$Encoder;->do_cr:Z

    if-eqz v11, :cond_a6

    add-int/lit8 v4, v3, 0x1

    .end local v3    # "op":I
    .restart local v4    # "op":I
    const/16 v11, 0xd

    aput-byte v11, v5, v3

    move v3, v4

    .line 674
    .end local v4    # "op":I
    .restart local v3    # "op":I
    :cond_a6
    add-int/lit8 v4, v3, 0x1

    .end local v3    # "op":I
    .restart local v4    # "op":I
    const/16 v11, 0xa

    aput-byte v11, v5, v3

    .line 675
    const/16 v2, 0x13

    move v7, v6

    .end local v6    # "p":I
    .restart local v7    # "p":I
    goto :goto_52

    .line 624
    .end local v4    # "op":I
    .end local v7    # "p":I
    .restart local v3    # "op":I
    .restart local v6    # "p":I
    :pswitch_b0
    add-int/lit8 v11, v6, 0x2

    move/from16 v0, p3

    if-gt v11, v0, :cond_11

    .line 627
    iget-object v11, p0, Lkhandroid/ext/apache/http/androidextra/Base64$Encoder;->tail:[B

    const/4 v12, 0x0

    aget-byte v11, v11, v12

    and-int/lit16 v11, v11, 0xff

    shl-int/lit8 v11, v11, 0x10

    add-int/lit8 v7, v6, 0x1

    .end local v6    # "p":I
    .restart local v7    # "p":I
    aget-byte v12, p1, v6

    and-int/lit16 v12, v12, 0xff

    shl-int/lit8 v12, v12, 0x8

    or-int/2addr v11, v12

    add-int/lit8 v6, v7, 0x1

    .end local v7    # "p":I
    .restart local v6    # "p":I
    aget-byte v12, p1, v7

    and-int/lit16 v12, v12, 0xff

    or-int v10, v11, v12

    .line 630
    const/4 v11, 0x0

    iput v11, p0, Lkhandroid/ext/apache/http/androidextra/Base64$Encoder;->tailLen:I

    goto/16 :goto_11

    .line 635
    :pswitch_d5
    add-int/lit8 v11, v6, 0x1

    move/from16 v0, p3

    if-gt v11, v0, :cond_11

    .line 637
    iget-object v11, p0, Lkhandroid/ext/apache/http/androidextra/Base64$Encoder;->tail:[B

    const/4 v12, 0x0

    aget-byte v11, v11, v12

    and-int/lit16 v11, v11, 0xff

    shl-int/lit8 v11, v11, 0x10

    iget-object v12, p0, Lkhandroid/ext/apache/http/androidextra/Base64$Encoder;->tail:[B

    const/4 v13, 0x1

    aget-byte v12, v12, v13

    and-int/lit16 v12, v12, 0xff

    shl-int/lit8 v12, v12, 0x8

    or-int/2addr v11, v12

    add-int/lit8 v7, v6, 0x1

    .end local v6    # "p":I
    .restart local v7    # "p":I
    aget-byte v12, p1, v6

    and-int/lit16 v12, v12, 0xff

    or-int v10, v11, v12

    .line 640
    const/4 v11, 0x0

    iput v11, p0, Lkhandroid/ext/apache/http/androidextra/Base64$Encoder;->tailLen:I

    move v6, v7

    .end local v7    # "p":I
    .restart local v6    # "p":I
    goto/16 :goto_11

    .line 679
    .end local v3    # "op":I
    .end local v6    # "p":I
    .restart local v4    # "op":I
    .restart local v7    # "p":I
    :cond_fc
    if-eqz p4, :cond_20c

    .line 685
    iget v11, p0, Lkhandroid/ext/apache/http/androidextra/Base64$Encoder;->tailLen:I

    sub-int v11, v7, v11

    add-int/lit8 v12, p3, -0x1

    if-ne v11, v12, :cond_168

    .line 686
    const/4 v8, 0x0

    .line 687
    .local v8, "t":I
    iget v11, p0, Lkhandroid/ext/apache/http/androidextra/Base64$Encoder;->tailLen:I

    if-lez v11, :cond_163

    iget-object v11, p0, Lkhandroid/ext/apache/http/androidextra/Base64$Encoder;->tail:[B

    add-int/lit8 v9, v8, 0x1

    .end local v8    # "t":I
    .local v9, "t":I
    aget-byte v11, v11, v8

    move v8, v9

    .end local v9    # "t":I
    .restart local v8    # "t":I
    move v6, v7

    .end local v7    # "p":I
    .restart local v6    # "p":I
    :goto_113
    and-int/lit16 v11, v11, 0xff

    shl-int/lit8 v10, v11, 0x4

    .line 688
    iget v11, p0, Lkhandroid/ext/apache/http/androidextra/Base64$Encoder;->tailLen:I

    sub-int/2addr v11, v8

    iput v11, p0, Lkhandroid/ext/apache/http/androidextra/Base64$Encoder;->tailLen:I

    .line 689
    add-int/lit8 v3, v4, 0x1

    .end local v4    # "op":I
    .restart local v3    # "op":I
    shr-int/lit8 v11, v10, 0x6

    and-int/lit8 v11, v11, 0x3f

    aget-byte v11, v1, v11

    aput-byte v11, v5, v4

    .line 690
    add-int/lit8 v4, v3, 0x1

    .end local v3    # "op":I
    .restart local v4    # "op":I
    and-int/lit8 v11, v10, 0x3f

    aget-byte v11, v1, v11

    aput-byte v11, v5, v3

    .line 691
    iget-boolean v11, p0, Lkhandroid/ext/apache/http/androidextra/Base64$Encoder;->do_padding:Z

    if-eqz v11, :cond_13e

    .line 692
    add-int/lit8 v3, v4, 0x1

    .end local v4    # "op":I
    .restart local v3    # "op":I
    const/16 v11, 0x3d

    aput-byte v11, v5, v4

    .line 693
    add-int/lit8 v4, v3, 0x1

    .end local v3    # "op":I
    .restart local v4    # "op":I
    const/16 v11, 0x3d

    aput-byte v11, v5, v3

    :cond_13e
    move v3, v4

    .line 695
    .end local v4    # "op":I
    .restart local v3    # "op":I
    iget-boolean v11, p0, Lkhandroid/ext/apache/http/androidextra/Base64$Encoder;->do_newline:Z

    if-eqz v11, :cond_155

    .line 696
    iget-boolean v11, p0, Lkhandroid/ext/apache/http/androidextra/Base64$Encoder;->do_cr:Z

    if-eqz v11, :cond_14e

    add-int/lit8 v4, v3, 0x1

    .end local v3    # "op":I
    .restart local v4    # "op":I
    const/16 v11, 0xd

    aput-byte v11, v5, v3

    move v3, v4

    .line 697
    .end local v4    # "op":I
    .restart local v3    # "op":I
    :cond_14e
    add-int/lit8 v4, v3, 0x1

    .end local v3    # "op":I
    .restart local v4    # "op":I
    const/16 v11, 0xa

    aput-byte v11, v5, v3

    :goto_154
    move v3, v4

    .line 719
    .end local v4    # "op":I
    .end local v8    # "t":I
    .restart local v3    # "op":I
    :cond_155
    :goto_155
    sget-boolean v11, Lkhandroid/ext/apache/http/androidextra/Base64$Encoder;->$assertionsDisabled:Z

    if-nez v11, :cond_1fe

    iget v11, p0, Lkhandroid/ext/apache/http/androidextra/Base64$Encoder;->tailLen:I

    if-eqz v11, :cond_1fe

    new-instance v11, Ljava/lang/AssertionError;

    invoke-direct {v11}, Ljava/lang/AssertionError;-><init>()V

    throw v11

    .line 687
    .end local v3    # "op":I
    .end local v6    # "p":I
    .restart local v4    # "op":I
    .restart local v7    # "p":I
    .restart local v8    # "t":I
    :cond_163
    add-int/lit8 v6, v7, 0x1

    .end local v7    # "p":I
    .restart local v6    # "p":I
    aget-byte v11, p1, v7

    goto :goto_113

    .line 699
    .end local v6    # "p":I
    .end local v8    # "t":I
    .restart local v7    # "p":I
    :cond_168
    iget v11, p0, Lkhandroid/ext/apache/http/androidextra/Base64$Encoder;->tailLen:I

    sub-int v11, v7, v11

    add-int/lit8 v12, p3, -0x2

    if-ne v11, v12, :cond_1e0

    .line 700
    const/4 v8, 0x0

    .line 701
    .restart local v8    # "t":I
    iget v11, p0, Lkhandroid/ext/apache/http/androidextra/Base64$Encoder;->tailLen:I

    const/4 v12, 0x1

    if-le v11, v12, :cond_1d5

    iget-object v11, p0, Lkhandroid/ext/apache/http/androidextra/Base64$Encoder;->tail:[B

    add-int/lit8 v9, v8, 0x1

    .end local v8    # "t":I
    .restart local v9    # "t":I
    aget-byte v11, v11, v8

    move v8, v9

    .end local v9    # "t":I
    .restart local v8    # "t":I
    move v6, v7

    .end local v7    # "p":I
    .restart local v6    # "p":I
    :goto_17e
    and-int/lit16 v11, v11, 0xff

    shl-int/lit8 v12, v11, 0xa

    iget v11, p0, Lkhandroid/ext/apache/http/androidextra/Base64$Encoder;->tailLen:I

    if-lez v11, :cond_1da

    iget-object v11, p0, Lkhandroid/ext/apache/http/androidextra/Base64$Encoder;->tail:[B

    add-int/lit8 v9, v8, 0x1

    .end local v8    # "t":I
    .restart local v9    # "t":I
    aget-byte v11, v11, v8

    move v8, v9

    .end local v9    # "t":I
    .restart local v8    # "t":I
    :goto_18d
    and-int/lit16 v11, v11, 0xff

    shl-int/lit8 v11, v11, 0x2

    or-int v10, v12, v11

    .line 703
    iget v11, p0, Lkhandroid/ext/apache/http/androidextra/Base64$Encoder;->tailLen:I

    sub-int/2addr v11, v8

    iput v11, p0, Lkhandroid/ext/apache/http/androidextra/Base64$Encoder;->tailLen:I

    .line 704
    add-int/lit8 v3, v4, 0x1

    .end local v4    # "op":I
    .restart local v3    # "op":I
    shr-int/lit8 v11, v10, 0xc

    and-int/lit8 v11, v11, 0x3f

    aget-byte v11, v1, v11

    aput-byte v11, v5, v4

    .line 705
    add-int/lit8 v4, v3, 0x1

    .end local v3    # "op":I
    .restart local v4    # "op":I
    shr-int/lit8 v11, v10, 0x6

    and-int/lit8 v11, v11, 0x3f

    aget-byte v11, v1, v11

    aput-byte v11, v5, v3

    .line 706
    add-int/lit8 v3, v4, 0x1

    .end local v4    # "op":I
    .restart local v3    # "op":I
    and-int/lit8 v11, v10, 0x3f

    aget-byte v11, v1, v11

    aput-byte v11, v5, v4

    .line 707
    iget-boolean v11, p0, Lkhandroid/ext/apache/http/androidextra/Base64$Encoder;->do_padding:Z

    if-eqz v11, :cond_1bf

    .line 708
    add-int/lit8 v4, v3, 0x1

    .end local v3    # "op":I
    .restart local v4    # "op":I
    const/16 v11, 0x3d

    aput-byte v11, v5, v3

    move v3, v4

    .line 710
    .end local v4    # "op":I
    .restart local v3    # "op":I
    :cond_1bf
    iget-boolean v11, p0, Lkhandroid/ext/apache/http/androidextra/Base64$Encoder;->do_newline:Z

    if-eqz v11, :cond_155

    .line 711
    iget-boolean v11, p0, Lkhandroid/ext/apache/http/androidextra/Base64$Encoder;->do_cr:Z

    if-eqz v11, :cond_1ce

    add-int/lit8 v4, v3, 0x1

    .end local v3    # "op":I
    .restart local v4    # "op":I
    const/16 v11, 0xd

    aput-byte v11, v5, v3

    move v3, v4

    .line 712
    .end local v4    # "op":I
    .restart local v3    # "op":I
    :cond_1ce
    add-int/lit8 v4, v3, 0x1

    .end local v3    # "op":I
    .restart local v4    # "op":I
    const/16 v11, 0xa

    aput-byte v11, v5, v3

    goto :goto_154

    .line 701
    .end local v6    # "p":I
    .restart local v7    # "p":I
    :cond_1d5
    add-int/lit8 v6, v7, 0x1

    .end local v7    # "p":I
    .restart local v6    # "p":I
    aget-byte v11, p1, v7

    goto :goto_17e

    :cond_1da
    add-int/lit8 v7, v6, 0x1

    .end local v6    # "p":I
    .restart local v7    # "p":I
    aget-byte v11, p1, v6

    move v6, v7

    .end local v7    # "p":I
    .restart local v6    # "p":I
    goto :goto_18d

    .line 714
    .end local v6    # "p":I
    .end local v8    # "t":I
    .restart local v7    # "p":I
    :cond_1e0
    iget-boolean v11, p0, Lkhandroid/ext/apache/http/androidextra/Base64$Encoder;->do_newline:Z

    if-eqz v11, :cond_1fa

    if-lez v4, :cond_1fa

    const/16 v11, 0x13

    if-eq v2, v11, :cond_1fa

    .line 715
    iget-boolean v11, p0, Lkhandroid/ext/apache/http/androidextra/Base64$Encoder;->do_cr:Z

    if-eqz v11, :cond_245

    add-int/lit8 v3, v4, 0x1

    .end local v4    # "op":I
    .restart local v3    # "op":I
    const/16 v11, 0xd

    aput-byte v11, v5, v4

    .line 716
    :goto_1f4
    add-int/lit8 v4, v3, 0x1

    .end local v3    # "op":I
    .restart local v4    # "op":I
    const/16 v11, 0xa

    aput-byte v11, v5, v3

    :cond_1fa
    move v6, v7

    .end local v7    # "p":I
    .restart local v6    # "p":I
    move v3, v4

    .end local v4    # "op":I
    .restart local v3    # "op":I
    goto/16 :goto_155

    .line 720
    :cond_1fe
    sget-boolean v11, Lkhandroid/ext/apache/http/androidextra/Base64$Encoder;->$assertionsDisabled:Z

    if-nez v11, :cond_21e

    move/from16 v0, p3

    if-eq v6, v0, :cond_21e

    new-instance v11, Ljava/lang/AssertionError;

    invoke-direct {v11}, Ljava/lang/AssertionError;-><init>()V

    throw v11

    .line 725
    .end local v3    # "op":I
    .end local v6    # "p":I
    .restart local v4    # "op":I
    .restart local v7    # "p":I
    :cond_20c
    add-int/lit8 v11, p3, -0x1

    if-ne v7, v11, :cond_224

    .line 726
    iget-object v11, p0, Lkhandroid/ext/apache/http/androidextra/Base64$Encoder;->tail:[B

    iget v12, p0, Lkhandroid/ext/apache/http/androidextra/Base64$Encoder;->tailLen:I

    add-int/lit8 v13, v12, 0x1

    iput v13, p0, Lkhandroid/ext/apache/http/androidextra/Base64$Encoder;->tailLen:I

    aget-byte v13, p1, v7

    aput-byte v13, v11, v12

    move v6, v7

    .end local v7    # "p":I
    .restart local v6    # "p":I
    move v3, v4

    .line 733
    .end local v4    # "op":I
    .restart local v3    # "op":I
    :cond_21e
    :goto_21e
    iput v3, p0, Lkhandroid/ext/apache/http/androidextra/Base64$Encoder;->op:I

    .line 734
    iput v2, p0, Lkhandroid/ext/apache/http/androidextra/Base64$Encoder;->count:I

    .line 736
    const/4 v11, 0x1

    return v11

    .line 727
    .end local v3    # "op":I
    .end local v6    # "p":I
    .restart local v4    # "op":I
    .restart local v7    # "p":I
    :cond_224
    add-int/lit8 v11, p3, -0x2

    if-ne v7, v11, :cond_242

    .line 728
    iget-object v11, p0, Lkhandroid/ext/apache/http/androidextra/Base64$Encoder;->tail:[B

    iget v12, p0, Lkhandroid/ext/apache/http/androidextra/Base64$Encoder;->tailLen:I

    add-int/lit8 v13, v12, 0x1

    iput v13, p0, Lkhandroid/ext/apache/http/androidextra/Base64$Encoder;->tailLen:I

    aget-byte v13, p1, v7

    aput-byte v13, v11, v12

    .line 729
    iget-object v11, p0, Lkhandroid/ext/apache/http/androidextra/Base64$Encoder;->tail:[B

    iget v12, p0, Lkhandroid/ext/apache/http/androidextra/Base64$Encoder;->tailLen:I

    add-int/lit8 v13, v12, 0x1

    iput v13, p0, Lkhandroid/ext/apache/http/androidextra/Base64$Encoder;->tailLen:I

    add-int/lit8 v13, v7, 0x1

    aget-byte v13, p1, v13

    aput-byte v13, v11, v12

    :cond_242
    move v6, v7

    .end local v7    # "p":I
    .restart local v6    # "p":I
    move v3, v4

    .end local v4    # "op":I
    .restart local v3    # "op":I
    goto :goto_21e

    .end local v3    # "op":I
    .end local v6    # "p":I
    .restart local v4    # "op":I
    .restart local v7    # "p":I
    :cond_245
    move v3, v4

    .end local v4    # "op":I
    .restart local v3    # "op":I
    goto :goto_1f4

    .end local v7    # "p":I
    .restart local v6    # "p":I
    :cond_247
    move v7, v6

    .end local v6    # "p":I
    .restart local v7    # "p":I
    move v4, v3

    .end local v3    # "op":I
    .restart local v4    # "op":I
    goto/16 :goto_52

    .line 618
    nop

    :pswitch_data_24c
    .packed-switch 0x0
        :pswitch_11
        :pswitch_b0
        :pswitch_d5
    .end packed-switch
.end method
