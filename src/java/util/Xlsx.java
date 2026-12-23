package util;

import java.io.IOException;
import java.io.OutputStream;
import java.nio.charset.StandardCharsets;
import java.util.List;
import java.util.zip.ZipEntry;
import java.util.zip.ZipOutputStream;

/** Penulis berkas Excel (.xlsx) satu lembar tanpa library tambahan. */
public class Xlsx {
    private static final String XML = "<?xml version=\"1.0\" encoding=\"UTF-8\" standalone=\"yes\"?>";
    private static final String NS = "http://schemas.openxmlformats.org/";

    public static void tulis(OutputStream keluar, List<Object[]> baris) throws IOException {
        try (ZipOutputStream zip = new ZipOutputStream(keluar, StandardCharsets.UTF_8)) {
            isi(zip, "[Content_Types].xml", "<Types xmlns=\"" + NS + "package/2006/content-types\">"
                    + "<Default Extension=\"rels\" ContentType=\"application/vnd.openxmlformats-package.relationships+xml\"/>"
                    + "<Default Extension=\"xml\" ContentType=\"application/xml\"/>"
                    + "<Override PartName=\"/xl/workbook.xml\" ContentType=\"application/vnd.openxmlformats-officedocument.spreadsheetml.sheet.main+xml\"/>"
                    + "<Override PartName=\"/xl/worksheets/sheet1.xml\" ContentType=\"application/vnd.openxmlformats-officedocument.spreadsheetml.worksheet+xml\"/>"
                    + "</Types>");
            isi(zip, "_rels/.rels", "<Relationships xmlns=\"" + NS + "package/2006/relationships\">"
                    + "<Relationship Id=\"rId1\" Type=\"" + NS + "officeDocument/2006/relationships/officeDocument\" Target=\"xl/workbook.xml\"/></Relationships>");
            isi(zip, "xl/workbook.xml", "<workbook xmlns=\"" + NS + "spreadsheetml/2006/main\" xmlns:r=\"" + NS
                    + "officeDocument/2006/relationships\"><sheets><sheet name=\"Laporan\" sheetId=\"1\" r:id=\"rId1\"/></sheets></workbook>");
            isi(zip, "xl/_rels/workbook.xml.rels", "<Relationships xmlns=\"" + NS + "package/2006/relationships\">"
                    + "<Relationship Id=\"rId1\" Type=\"" + NS + "officeDocument/2006/relationships/worksheet\" Target=\"worksheets/sheet1.xml\"/></Relationships>");
            StringBuilder s = new StringBuilder("<worksheet xmlns=\"" + NS + "spreadsheetml/2006/main\">"
                    + "<cols><col min=\"1\" max=\"11\" width=\"18\" customWidth=\"1\"/></cols><sheetData>");
            for (Object[] b : baris) {
                s.append("<row>");
                for (Object nilai : b) {
                    if (nilai instanceof Number) {
                        s.append("<c><v>").append(nilai).append("</v></c>");
                    } else {
                        // inlineStr: teks tidak pernah dibaca Excel sebagai rumus
                        s.append("<c t=\"inlineStr\"><is><t>").append(aman(String.valueOf(nilai))).append("</t></is></c>");
                    }
                }
                s.append("</row>");
            }
            isi(zip, "xl/worksheets/sheet1.xml", s.append("</sheetData></worksheet>").toString());
        }
    }

    private static String aman(String teks) {
        return H.e(teks.replaceAll("[\\x00-\\x08\\x0B\\x0C\\x0E-\\x1F]", " "));
    }

    private static void isi(ZipOutputStream zip, String nama, String badan) throws IOException {
        zip.putNextEntry(new ZipEntry(nama));
        zip.write((XML + badan).getBytes(StandardCharsets.UTF_8));
        zip.closeEntry();
    }
}
