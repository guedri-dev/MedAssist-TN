package com.medassist.backend.service;

import com.lowagie.text.Document;
import com.lowagie.text.DocumentException;
import com.lowagie.text.Element;
import com.lowagie.text.Font;
import com.lowagie.text.PageSize;
import com.lowagie.text.Paragraph;
import com.lowagie.text.Phrase;
import com.lowagie.text.pdf.PdfPCell;
import com.lowagie.text.pdf.PdfPTable;
import com.lowagie.text.pdf.PdfWriter;
import com.medassist.backend.dto.StatsResponse;
import com.medassist.backend.repository.AppointmentRepository;
import com.medassist.backend.repository.MedicationRepository;
import com.medassist.backend.repository.UserRepository;
import lombok.RequiredArgsConstructor;
import org.apache.poi.ss.usermodel.Cell;
import org.apache.poi.ss.usermodel.Row;
import org.apache.poi.ss.usermodel.Sheet;
import org.apache.poi.ss.usermodel.Workbook;
import org.apache.poi.xssf.usermodel.XSSFWorkbook;
import org.springframework.stereotype.Service;

import java.io.ByteArrayOutputStream;
import java.io.IOException;
import java.time.LocalDateTime;
import java.time.format.DateTimeFormatter;

@Service
@RequiredArgsConstructor
public class AdminExportService {

    private final UserRepository userRepository;
    private final MedicationRepository medicationRepository;
    private final AppointmentRepository appointmentRepository;

    public StatsResponse computeAdminStats() {
        long users = userRepository.count();
        long admins = userRepository.countByRole("ADMIN");
        long meds = medicationRepository.count();
        long appts = appointmentRepository.count();
        return new StatsResponse(users, admins, meds, appts);
    }

    public byte[] exportAdminStatsPdf() {
        StatsResponse s = computeAdminStats();
        LocalDateTime now = LocalDateTime.now();

        try (ByteArrayOutputStream baos = new ByteArrayOutputStream()) {
            Document doc = new Document(PageSize.A4);
            PdfWriter.getInstance(doc, baos);
            doc.open();

            Font titleFont = new Font(Font.HELVETICA, 18, Font.BOLD);
            Font subtitleFont = new Font(Font.HELVETICA, 11, Font.NORMAL);

            Paragraph title = new Paragraph("MedAssist TN - Statistiques (Admin)", titleFont);
            title.setAlignment(Element.ALIGN_CENTER);
            doc.add(title);

            String dateStr = now.format(DateTimeFormatter.ofPattern("yyyy-MM-dd HH:mm"));
            Paragraph subtitle = new Paragraph("Export généré le: " + dateStr, subtitleFont);
            subtitle.setAlignment(Element.ALIGN_CENTER);
            subtitle.setSpacingAfter(18);
            doc.add(subtitle);

            PdfPTable table = new PdfPTable(2);
            table.setWidthPercentage(90);
            table.setSpacingBefore(10);
            table.setWidths(new float[]{3f, 2f});

            addHeaderCell(table, "Indicateur");
            addHeaderCell(table, "Valeur");

            addRow(table, "Utilisateurs", String.valueOf(s.getUsersCount()));
            addRow(table, "Administrateurs", String.valueOf(s.getAdminsCount()));
            addRow(table, "Médicaments", String.valueOf(s.getMedicationsCount()));
            addRow(table, "Rendez-vous", String.valueOf(s.getAppointmentsCount()));

            doc.add(table);
            doc.close();

            return baos.toByteArray();
        } catch (IOException | DocumentException e) {
            throw new RuntimeException("Failed to generate PDF", e);
        }
    }

    public byte[] exportAdminStatsExcel() {
        StatsResponse s = computeAdminStats();
        LocalDateTime now = LocalDateTime.now();

        try (Workbook wb = new XSSFWorkbook(); ByteArrayOutputStream baos = new ByteArrayOutputStream()) {
            Sheet sheet = wb.createSheet("Statistiques");

            int r = 0;
            Row header = sheet.createRow(r++);
            Cell h0 = header.createCell(0);
            h0.setCellValue("Indicateur");
            Cell h1 = header.createCell(1);
            h1.setCellValue("Valeur");

            addExcelRow(sheet, r++, "Export généré le", now.format(DateTimeFormatter.ofPattern("yyyy-MM-dd HH:mm")));
            r++;

            addExcelRow(sheet, r++, "Utilisateurs", String.valueOf(s.getUsersCount()));
            addExcelRow(sheet, r++, "Administrateurs", String.valueOf(s.getAdminsCount()));
            addExcelRow(sheet, r++, "Médicaments", String.valueOf(s.getMedicationsCount()));
            addExcelRow(sheet, r++, "Rendez-vous", String.valueOf(s.getAppointmentsCount()));

            sheet.autoSizeColumn(0);
            sheet.autoSizeColumn(1);

            wb.write(baos);
            return baos.toByteArray();
        } catch (IOException e) {
            throw new RuntimeException("Failed to generate Excel", e);
        }
    }

    private void addExcelRow(Sheet sheet, int rowIdx, String k, String v) {
        Row row = sheet.createRow(rowIdx);
        row.createCell(0).setCellValue(k);
        row.createCell(1).setCellValue(v);
    }

    private void addHeaderCell(PdfPTable table, String text) {
        PdfPCell cell = new PdfPCell(new Phrase(text));
        cell.setPadding(8);
        cell.setHorizontalAlignment(Element.ALIGN_CENTER);
        cell.setBackgroundColor(new java.awt.Color(229, 231, 235));
        table.addCell(cell);
    }

    private void addRow(PdfPTable table, String k, String v) {
        PdfPCell c1 = new PdfPCell(new Phrase(k));
        c1.setPadding(8);
        PdfPCell c2 = new PdfPCell(new Phrase(v));
        c2.setPadding(8);
        table.addCell(c1);
        table.addCell(c2);
    }
}
