# Manga

## Download

### MangaBats.com

```javascript
var downloadScript = "";
document
	.querySelectorAll(".container-chapter-reader > img")
	.forEach((element, index) => {
		const fileUrl = element.getAttribute("src");
		const fileExt = fileUrl.split(".").pop();
		downloadScript += `wget "${fileUrl}" --referer=https://www.mangabats.com/ --output-document=image-${`${index}`.padStart(3, "0")}.${fileExt} && sleep .5\n`;
	});
console.log(downloadScript);
```

### MangaDex.org

```javascript
async function downloadImage(imageSrc, fileName) {
	const image = await fetch(imageSrc);
	const imageBlog = await image.blob();
	const imageURL = URL.createObjectURL(imageBlog);

	const link = document.createElement("a");
	link.href = imageURL;
	link.download = fileName;
	document.body.appendChild(link);
	link.click();
	document.body.removeChild(link);
}

document
	.querySelectorAll(".md--reader-chapter img.img")
	.forEach((element, index) => {
		console.log(`${index} - ${element.getAttribute("src")}`);
		downloadImage(
			element.getAttribute("src"),
			`image-${`${index}`.padStart(3, "0")}`,
		);
	});
```
