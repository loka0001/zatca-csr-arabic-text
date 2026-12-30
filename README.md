# The signature is valid, the Arabic text is not

[![verify](https://github.com/loka0001/zatca-csr-arabic-text/actions/workflows/verify.yml/badge.svg)](https://github.com/loka0001/zatca-csr-arabic-text/actions/workflows/verify.yml)

A reproduction of a text encoding problem in [SallaApp/ZATCA](https://github.com/SallaApp/ZATCA), with a fix that adds no dependency.

![Whiteboard: a merchant types an Arabic business category, the certificate request is signed correctly, and the text reads back broken](board.png)

## What happens

A merchant registers an e-invoicing device with a certificate request (CSR). If the device serial, location or industry contains Arabic, the request is signed correctly but the text inside it is broken:

```
sent: [تجارة التجزئة] 25 bytes
read: [ØªØ¬Ø§Ø±Ø© Ø§Ù·ØªØ¬Ø²Ø¦Ø©] 49 bytes
```

The library writes these fields to an OpenSSL config section and refers to it with `subjectAltName=dirName:subject`. OpenSSL always reads that section as single-byte text, so each byte of an Arabic letter becomes its own character. The [OpenSSL source](https://github.com/openssl/openssl/blob/openssl-3.5.0/crypto/x509/v3_san.c) has a note about it in `do_dirname`:

```c
/* FIXME: should allow other character types... */
ret = X509V3_NAME_from_section(nm, sk, MBSTRING_ASC);
```

ZATCA's [technical guideline](https://zatca.gov.sa/en/E-Invoicing/Introduction/Guidelines/Documents/E-invoicing-Detailed-Technical-Guideline.pdf) says the Fatoora portal lists the serial number, location and industry of each device, taken from its CSR.

## Run it

You need Docker.

```sh
./run.sh
```

It creates nine requests with the original library and nine with the fixed one: three ZATCA templates, each with English, Arabic and mixed text. PHP writes them. Ruby reads them back, so the library's own code is not checking itself.

| | Before | After |
| --- | --- | --- |
| Valid signatures | 9 of 9 | 9 of 9 |
| Requests with all text intact | 3 of 9, English only | 9 of 9 |

![Output of run.sh: Arabic text broken before the fix and intact after it (production rows shown)](docs/run.png)

`run.sh` exits non-zero if any output differs from [`expected/`](expected), and CI runs it on every push.

```
run.sh            build and run the comparison
demo/             PHP writes the requests, Ruby reads them back
fix.diff          the change to the library, with its tests
expected/         recorded output before and after
```

## The fix

[`fix.diff`](fix.diff) encodes the five fields as `UTF8String` with phpseclib, which the library already uses, and passes the result to OpenSSL as `subjectAltName=DER:...`. The character rules added in [#95](https://github.com/SallaApp/ZATCA/pull/95) still apply.

On `716862a`, the four new test cases fail without the fix. With it, the full suite passes: 31 tests, 72 assertions.

## Decisions for the maintainers

- **Outer spaces.** `" Retail "` used to come back as `"Retail"`, because OpenSSL trims config values. With the fix the spaces stay. `./run.sh` shows both.
- **Invalid UTF-8** now raises `CSRValidationException` instead of being signed.
- **Subclasses** that add other subject fields now get the same exception, because the fix knows only the five fields the library sends.

## Limits

- Everything runs locally with made-up data. Nothing was sent to ZATCA, and I do not claim that ZATCA rejects the old requests.
- The organization name, in the main subject, is not affected. Arabic there already survives.

## About

By [Malek Mesbah](https://github.com/loka0001). Not affiliated with Salla or ZATCA. `fix.diff` changes MIT-licensed code by the Salla team; the rest of this repository is MIT licensed too.
