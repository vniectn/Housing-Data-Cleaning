	

--Standardize datetime 

Select SaleDate from dbo.NashvilleHousing; 
Select SaleDateConverted from dbo.NashvilleHousing;

Alter Table NashvilleHousing
Add SaleDateConverted Date;

Update NashvilleHousing
Set SaleDateConverted = CONVERT (Date,SaleDate);	

-- Populate Property Addresss Data

Select *
from dbo.NashvilleHousing
order by ParcelID

Select a.ParcelID,a.PropertyAddress,B.ParcelID,B.PropertyAddress,
ISNULL(A.PropertyAddress,b.PropertyAddress) -- Fill the null with address with same parcelID
from dbo.NashvilleHousing as A
Join dbo.NashvilleHousing as B
 on A.ParcelID = B.ParcelID
 And A.[UniqueID ] <> b.[UniqueID ]
 where a.PropertyAddress is null

UPDATE A 
SET PropertyAddress = ISNULL(A.PropertyAddress,b.PropertyAddress)
from dbo.NashvilleHousing as A
Join dbo.NashvilleHousing as B
 on A.ParcelID = B.ParcelID
 And A.[UniqueID ] <> b.[UniqueID ]
 where a.PropertyAddress is null

 --Breaking Out Address in columns (Address, City , State)

 Select PropertyAddress
 from dbo.NashvilleHousing

 Select SUBSTRING (PropertyAddress,1, CHARINDEX (',',PropertyAddress)-1) as Address1,
 SUBSTRING (PropertyAddress, CHARINDEX (',',PropertyAddress)+1,LEN (PropertyAddress)) as Address2

  from dbo.NashvilleHousing

  Alter Table NashvilleHousing
Add PropertySplitAddress Nvarchar(255);

Update NashvilleHousing
Set PropertySplitAddress = SUBSTRING (PropertyAddress,1, CHARINDEX (',',PropertyAddress)-1) 

Alter Table NashvilleHousing
Add PropertySplitCity Nvarchar(255);

Update NashvilleHousing
Set PropertySplitCity =  SUBSTRING (PropertyAddress, CHARINDEX (',',PropertyAddress)+1,LEN (PropertyAddress))


 Select *
 from dbo.NashvilleHousing


 Select OwnerAddress
 from dbo.NashvilleHousing

 Select PARSENAME (REPLACE(OwnerAddress,',','.'),3) ,
		PARSENAME (REPLACE(OwnerAddress,',','.'),2) ,
		PARSENAME (REPLACE(OwnerAddress,',','.'),1) 
 from dbo.NashvilleHousing


   Alter Table NashvilleHousing
Add OwnerSplitAddress Nvarchar(255);

Update NashvilleHousing
Set OwnerSplitAddress = PARSENAME (REPLACE(OwnerAddress,',','.'),3)

Alter Table NashvilleHousing
Add OwnerSplitCity Nvarchar(255);

Update NashvilleHousing
Set OwnerSplitCity =  PARSENAME (REPLACE(OwnerAddress,',','.'),2)

Alter Table NashvilleHousing
Add OwnerSplitState Nvarchar(255);

Update NashvilleHousing
Set OwnerSplitState =  PARSENAME (REPLACE(OwnerAddress,',','.'),1)

 Select *
 from dbo.NashvilleHousing


 -- Change Y and N to Yes and No in 'SoldAsVacant'

 Select Distinct(SoldAsVacant), 
 Count(SoldAsVacant) As TotalCount --Select the non-repeatable values,Count the total Number of the values
  from dbo.NashvilleHousing 
  Group By SoldAsVacant
  Order By Count(SoldAsVacant)
  

  Select SoldAsVacant,
  CASE When SoldAsVacant = 'y' THEN 'Yes'
	   When SoldAsVacant = 'N' THEN 'No'
	   ELSE SoldAsVacant
  END
  from dbo.NashvilleHousing 

  UPDATE NashvilleHousing 
  SET SoldAsVacant = 
       CASE When SoldAsVacant = 'y' THEN 'Yes'
	   When SoldAsVacant = 'N' THEN 'No'
	   ELSE SoldAsVacant 
  END

  ---Remove Duplicate

  WITH RowNumCTE AS (
 Select *,
	ROW_NUMBER() OVER(
	PARTITION BY ParcelID,
				 PropertyAddress,
				 SalePrice,
				 SaleDate,
				 LegalReference
				 ORDER BY
					UniqueID
					) row_num
 from dbo.NashvilleHousing
 --order by ParcelID
 )
 Select * from RowNumCTE 
 Where row_num >1 
 Order By PropertyAddress


 --- Delete Unused Columns

  Select *
 from dbo.NashvilleHousing

 ALTER TABLE dbo.NashvilleHousing
 Drop Column OwnerAddress,TaxDistrict,PropertyAddress

  ALTER TABLE dbo.NashvilleHousing
 Drop Column SaleDate