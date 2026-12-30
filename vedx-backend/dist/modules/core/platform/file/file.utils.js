import config from '../../../../config/index.js';
import { FileExtension, getMimeForExtension } from './file.constants.js';
export function sanitizeFileName(name) {
    if (!name)
        return 'file';
    // Remove path traversal, control chars, and weird symbols
    const clean = name.replace(/[/\\?%*:|"<>]/g, '_').trim();
    return clean.substring(0, 200) || 'file';
}
export function getPublicUrl(key) {
    if (!key)
        return null;
    const bucket = config.storageBucket;
    const publicUrl = config.storagePublicUrl;
    if (!publicUrl || !bucket)
        return key;
    return `${publicUrl.replace(/\/+$/, '')}/${bucket}/${key.replace(/^\/+/, '')}`;
}
/**
 * Sniffs genuine FileExtension from buffer header magic bytes.
 * Fast, non-blocking, zero external dependencies.
 */
export function sniffExtensionFromBuffer(buf) {
    if (!buf || buf.length < 4)
        return null;
    // JPEG: FF D8 FF
    if (buf[0] === 0xff && buf[1] === 0xd8 && buf[2] === 0xff) {
        return FileExtension.JPG;
    }
    // PNG: 89 50 4E 47 0D 0A 1A 0A
    if (buf.length >= 8 &&
        buf[0] === 0x89 &&
        buf[1] === 0x50 &&
        buf[2] === 0x4e &&
        buf[3] === 0x47 &&
        buf[4] === 0x0d &&
        buf[5] === 0x0a &&
        buf[6] === 0x1a &&
        buf[7] === 0x0a) {
        return FileExtension.PNG;
    }
    // GIF: "GIF87a" or "GIF89a"
    if (buf.length >= 6 &&
        buf[0] === 0x47 &&
        buf[1] === 0x49 &&
        buf[2] === 0x46 &&
        buf[3] === 0x38 &&
        (buf[4] === 0x37 || buf[4] === 0x39) &&
        buf[5] === 0x61) {
        return FileExtension.GIF;
    }
    // WEBP: "RIFF" .... "WEBP"
    if (buf.length >= 12 &&
        buf[0] === 0x52 &&
        buf[1] === 0x49 &&
        buf[2] === 0x46 &&
        buf[3] === 0x46 &&
        buf[8] === 0x57 &&
        buf[9] === 0x45 &&
        buf[10] === 0x42 &&
        buf[11] === 0x50) {
        return FileExtension.WEBP;
    }
    // PDF: "%PDF-" (25 50 44 46 2D)
    if (buf[0] === 0x25 && buf[1] === 0x50 && buf[2] === 0x44 && buf[3] === 0x46) {
        return FileExtension.PDF;
    }
    // ZIP / DOCX / XLSX / PPTX: "PK\x03\x04"
    if (buf[0] === 0x50 && buf[1] === 0x4b && buf[2] === 0x03 && buf[3] === 0x04) {
        return FileExtension.ZIP;
    }
    // MP4 / MOV: "...ftyp"
    if (buf.length >= 8 && buf[4] === 0x66 && buf[5] === 0x74 && buf[6] === 0x79 && buf[7] === 0x70) {
        return FileExtension.MP4;
    }
    // SVG: starts with "<svg" or "<?xml" with "<svg"
    const startStr = buf.subarray(0, Math.min(buf.length, 512)).toString('utf8').trim().toLowerCase();
    if (startStr.startsWith('<svg') || (startStr.startsWith('<?xml') && startStr.includes('<svg'))) {
        return FileExtension.SVG;
    }
    return null;
}
/**
 * Derives standard MIME type by sniffing the extension from header magic bytes.
 */
export function sniffMimeTypeFromBuffer(buf) {
    const ext = sniffExtensionFromBuffer(buf);
    return ext ? getMimeForExtension(ext) : null;
}
/**
 * Sanitizes SVG content by stripping dangerous tags, event handlers, and external entity declarations.
 */
export function sanitizeSvgContent(rawSvg) {
    if (!rawSvg)
        return '';
    return rawSvg
        .replace(/<!ENTITY[\s\S]*?>/gi, '') // Strip XXE
        .replace(/<!DOCTYPE[\s\S]*?>/gi, '') // Strip doctype entities
        .replace(/<script[\s\S]*?<\/script>/gi, '') // Strip script tags
        .replace(/<foreignObject[\s\S]*?<\/foreignObject>/gi, '') // Strip foreignObject
        .replace(/\son\w+\s*=\s*(['"]).*?\1/gi, '') // Strip inline on* handlers
        .replace(/\son\w+\s*=\s*[^\s>]+/gi, '')
        .replace(/href\s*=\s*(['"])javascript:.*?\1/gi, 'href=""');
}
